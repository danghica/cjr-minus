"""Read Lean declarations in the terminal or build an offline HTML reference."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from html import escape
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from urllib.parse import quote


if __package__:
    from . import diagram, explanations
else:
    import diagram
    import explanations


EXPORTER = Path(__file__).with_name("Export.lean").resolve()
CSS = """
:root {color-scheme:light dark;font:16px/1.5 system-ui,sans-serif}
body {max-width:68rem;margin:2rem auto;padding:0 1.2rem 4rem}
h1,h2 {line-height:1.2;overflow-wrap:anywhere}
h2 {font-size:1.2rem} a {color:LinkText} summary {cursor:pointer}
article {padding:1em 0 1.5em;border-top:1px solid GrayText}
pre {padding:1em;white-space:pre-wrap;overflow-wrap:anywhere;background:rgba(128,128,128,.09)}
code,pre {font:0.92rem/1.55 ui-monospace,monospace} small {opacity:.8}
ul {padding-left:1.4em} nav {margin-bottom:1em}
"""


def page(title, content):
    return (f'<!doctype html><html lang="en"><meta charset="utf-8">'
            f'<meta name="viewport" content="width=device-width,initial-scale=1">'
            f'<title>{escape(title)}</title><style>{CSS}{diagram.CSS}</style><main>{content}</main></html>\n')


def anchor(name):
    return "#" + quote(name, safe="")


def declaration(d, links):
    name = escape(d["name"])
    _, _, body = d["readable"].partition("\n")
    doc = f'<p>{escape(d["doc"])}</p>' if d["doc"] else ""
    explanation = ""
    if d.get("explanation"):
        explanation = ('<section class="explanation"><h3>AI-generated explanation</h3>'
                       f'<p>{escape(d["explanation"])}</p></section>')
    refs = []
    for identity in sorted(d["references"]):
        if identity in links:
            label, url = links[identity]
            refs.append(f'<a href="{url}">{escape(label)}</a>')
    related = '<p>Uses ' + ', '.join(refs) + '</p>' if refs else ""
    proof = []
    for identity in sorted(d["proofReferences"]):
        if identity in links:
            label, url = links[identity]
            proof.append(f'<a href="{url}">{escape(label)}</a>')
    if proof:
        related += '<p>Used by the proof: ' + ', '.join(proof) + '</p>'
    return (f'<article id="{name}"><h2>{escape(d["kind"])} <code>{name}</code></h2>'
            f'<small>Line {d["line"]}</small>{doc}{explanation}<pre>{escape(body)}</pre>'
            f'<details><summary>Lean source</summary><pre>{escape(d["source"])}</pre></details>'
            f'<details><summary>Lean type</summary><pre>{escape(d["type"])}</pre></details>{related}'
            '</article>')


def coverage(declarations):
    available = sum(bool(d.get("explanation")) for d in declarations)
    return f"{available} of {len(declarations)} declarations have an AI-generated explanation."


def graph_nodes(entries, links):
    nodes = {}
    for identity, (name, url) in links.items():
        d, source = entries[identity]
        nodes[identity] = {"name": name.rsplit(".", 1)[-1], "file": source, "href": url,
                           "kind": d["kind"], "explanation": {"description": d.get("explanation")},
                           "statement": sorted(set(d["references"]) & links.keys()),
                           "proof": sorted(set(d["proofReferences"]) & links.keys())}
    return nodes


def source_page(source, declarations, links, entries, home=None):
    nav = '<a href="#graph-heading">Dependency graph</a>'
    if home:
        nav = f'<a href="{home}">Declaration index</a> · ' + nav
    articles = "".join(declaration(d, links) for d in declarations)
    graph = diagram.graph(graph_nodes(entries, links), local=True)
    return page(source, f'<nav>{nav}</nav><h1>{escape(source)}</h1><p>{coverage(declarations)}</p>'
                + (articles or "<p>No named theorems or definitions.</p>") + graph)


def add_explanations(declarations, args):
    explanations.explain(declarations, args.explanation_cache, args.explanations,
                         args.llm_model, args.llm_timeout)


def export(source):
    with tempfile.TemporaryDirectory() as tmp:
        data = Path(tmp) / "declarations.json"
        # A dedicated file keeps output from commands such as #eval out of our data.
        proc = subprocess.run(["lake", "env", "lean", "--run", str(EXPORTER), str(data), str(source)], stdout=subprocess.PIPE, text=True)
        if proc.returncode:
            raise ValueError(proc.stdout.strip() or "Lean could not read the selected sources")
        return json.loads(data.read_text(encoding="utf-8"))


def select(declarations, name):
    if name is None:
        return declarations
    exact = [d for d in declarations if d["name"] == name]
    matches = exact or [d for d in declarations if d["name"].endswith("." + name)]
    if not matches:
        raise ValueError(f"No declaration named {name}")
    if len(matches) > 1:
        raise ValueError("Use a qualified declaration name. Matches include " +
                         ", ".join(d["name"] for d in matches))
    return matches


def write_html(path, content):
    if path.suffix.lower() != ".html":
        raise ValueError(f"Expected an .html output file, got {path}")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


def render(args):
    if not args.source.is_file() or args.source.suffix != ".lean":
        raise ValueError(f"Expected a .lean source file, got {args.source}")
    result = export(args.source)
    declarations = select(result["declarations"], args.name)
    add_explanations(declarations, args)
    if args.output:
        links = {d["identity"]: (d["name"], anchor(d["name"])) for d in declarations}
        entries = {d["identity"]: (d, str(args.source)) for d in declarations}
        write_html(args.output, source_page(str(args.source), declarations, links, entries))
    else:
        print("\n\n".join(d["readable"] + ("\nAI-generated explanation\n" + d["explanation"]
                              if d.get("explanation") else "") for d in declarations))


def build(args):
    files = set()
    for source in args.sources:
        if source.is_dir():
            files.update(p.resolve() for p in source.rglob("*.lean")
                         if not any(part.startswith(".") for part in p.relative_to(source).parts))
        elif source.is_file() and source.suffix == ".lean":
            files.add(source.resolve())
        else:
            raise ValueError(f"Expected a .lean file or source directory, got {source}")
    if not files:
        raise ValueError("No .lean source files found")
    paths = [Path(os.path.relpath(p)) for p in sorted(files)]
    # Lean retains state for imported syntax extensions for the life of a process.
    # A fresh frontend per file bounds memory even when many modules import Lean.
    def read(path):
        print(f"Reading {path}", file=sys.stderr, flush=True)
        return export(path)

    with ThreadPoolExecutor(max_workers=2) as workers:
        futures = [workers.submit(read, path) for path in paths]
        try:
            modules = [future.result() for future in futures]
        finally:
            for future in futures:
                future.cancel()
    write_reference(modules, args)


def write_reference(modules, args):
    entries = {d["identity"]: (d, m["file"]) for m in modules for d in m["declarations"]}
    declarations = [d for d, _ in entries.values()]
    add_explanations(declarations, args)
    files = [Path(m["file"]).resolve() for m in modules]
    # Mirror paths even for a source collection outside the current project.
    root = Path(os.path.commonpath([Path.cwd(), *(p.parent for p in files)]))
    destinations = {
        m["file"]: args.output / "modules" / Path(m["file"]).resolve().relative_to(root).with_suffix(".lean.html")
        for m in modules
    }
    targets = {d["identity"]: (d["name"], destinations[m["file"]])
               for m in modules for d in m["declarations"]}
    index = []
    count = 0
    for module in modules:
        source = Path(module["file"])
        decls = module["declarations"]
        dest = destinations[module["file"]]
        home = quote(os.path.relpath(args.output / "index.html", dest.parent))
        url = quote(dest.relative_to(args.output).as_posix())
        links = {}
        neighborhood = {d["identity"] for d in decls}
        for d in decls:
            neighborhood.update(d["references"])
            neighborhood.update(d["proofReferences"])
        for identity in sorted(neighborhood & targets.keys()):
            name, target = targets[identity]
            relative = "" if dest == target else quote(os.path.relpath(target, dest.parent))
            links[identity] = (name, relative + anchor(name))
        write_html(dest, source_page(str(source), decls, links, entries, home))
        links = "".join(f'<li><a href="{url}{anchor(d["name"])}">{escape(d["name"])}</a></li>'
                        for d in decls)
        index.append(f'<section><h2><a href="{url}">{escape(str(source))}</a></h2>'
                     f'<ul>{links}</ul></section>')
        count += len(decls)
    project_links = {identity: (name, quote(target.relative_to(args.output).as_posix()) + anchor(name))
                     for identity, (name, target) in targets.items()}
    overview = diagram.graph(graph_nodes(entries, project_links), local=False)
    write_html(args.output / "index.html", page("Lean declaration index",
               f'<h1>Lean declaration index</h1><p>{count} declarations in {len(modules)} files</p>'
               + f"<p>{coverage(declarations)}</p>" + overview + "".join(index)))
    print(f'{count} declarations in {len(modules)} files. Open {args.output / "index.html"}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    single = commands.add_parser("render", help="Read declarations from a Lean file")
    single.add_argument("source", type=Path)
    single.add_argument("--name", help="Select a full name or unique suffix")
    single.add_argument("--output", type=Path, help="Write standalone HTML (default: terminal text)")
    many = commands.add_parser("build", help="Build a linked HTML index and source pages")
    many.add_argument("--sources", nargs="+", type=Path, default=[Path("Cjr")],
                      help="Lean files or directories (default: Cjr)")
    many.add_argument("--output", type=Path, required=True, help="Destination directory for HTML")
    for command in (single, many):
        command.add_argument("--explanations", choices=["offline", "auto"], default="offline",
                             help="Read matching cached text, or use Codex to generate missing explanations")
        command.add_argument("--explanation-cache", type=Path, default=Path("output/lean-explanations"),
                             help="Directory for content-addressed explanations")
        command.add_argument("--llm-model", help="Codex model for explanation generation and cache lookup")
        command.add_argument("--llm-timeout", type=int, default=180, help="Seconds per generation request")
    args = parser.parse_args()
    try:
        (render if args.command == "render" else build)(args)
    except (OSError, ValueError) as error:
        parser.exit(1, f"lean-readable: {error}\n")


if __name__ == "__main__":
    main()
