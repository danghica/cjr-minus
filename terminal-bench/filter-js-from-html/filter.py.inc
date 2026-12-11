from difflib import SequenceMatcher
from html import unescape
from html.parser import HTMLParser
import os
from pathlib import Path
import re
import sys
from tempfile import NamedTemporaryFile

sys.path.insert(0, str(Path(__file__).with_name("filter_vendor")))
import html5lib

HTML = "{http://www.w3.org/1999/xhtml}"
BLOCKED = {"script", "iframe", "frame", "frameset", "object", "embed", "applet", "base", "portal"}
VOID = {"frame", "embed", "base", "meta", "link"}
URL_ATTRS = {"action", "background", "cite", "formaction", "href", "longdesc",
             "manifest", "poster", "profile", "src", "usemap"}
SCHEME = re.compile(r"^([a-z][a-z0-9+.-]*):", re.I)
ATTR = re.compile(r"""[\s/]+([^\s/=><]+)(?:\s*=\s*("[^"]*"|'[^']*'|[^\s>]+))?""")


def allowed_url(value):
    normalized = value.translate({9: None, 10: None, 13: None})
    normalized = normalized.lstrip("".join(chr(i) for i in range(33)))
    match = SCHEME.match(normalized)
    return match is None or match[1].lower() in {"http", "https", "mailto", "tel", "ftp"}


def allowed_css(value):
    if any(c in value for c in ("\\", "@", "<")):
        return False
    functions = re.findall(r"([a-z-]+)\s*\(", value, re.I)
    return all(name.lower() in {"rgb", "rgba", "hsl", "hsla"} for name in functions)


def blocked_element(name, attrs):
    return name in BLOCKED or name == "meta" and "http-equiv" in attrs


def blocked_attribute(name, value):
    if name.startswith("on") or ":" in name or name.startswith("{") or name in {"srcdoc", "ping"}:
        return True
    if name == "srcset":
        return any(not allowed_url(candidate.strip().split()[0])
                   for candidate in value.split(",") if candidate.strip())
    if name == "style":
        return not allowed_css(value)
    return name in URL_ATTRS and not allowed_url(value)


class SourceSpans(HTMLParser):
    def __init__(self, data):
        super().__init__(convert_charrefs=False)
        self.source = data.decode("latin-1")
        self.lines = [0] + [m.end() for m in re.finditer("\n", self.source)]
        self.removed = []
        self.pending = None

    def absolute_position(self):
        line, column = self.getpos()
        return self.lines[line - 1] + column

    def handle_starttag(self, name, attrs):
        if self.pending is not None:
            return
        start = self.absolute_position()
        raw = self.get_starttag_text()
        if blocked_element(name, dict(attrs)) or name in {"svg", "math"}:
            if name in VOID:
                self.removed.append((start, start + len(raw)))
            else:
                self.pending = name, start
            return
        for match in ATTR.finditer(raw, len(name) + 1, len(raw) - 1):
            attribute = match[1].lower()
            token = match[2] or ""
            if token.startswith(("'", '"')):
                token = token[1:-1]
            if blocked_attribute(attribute, unescape(token)):
                self.removed.append((start + match.start(), start + match.end()))

    def handle_startendtag(self, name, attrs):
        self.handle_starttag(name, attrs)
        if self.pending is not None and self.pending == (name, self.absolute_position()):
            self.removed.append((self.absolute_position(), self.absolute_position() + len(self.get_starttag_text())))
            self.pending = None

    def handle_endtag(self, name):
        if self.pending is not None and name == self.pending[0]:
            end = self.source.find(">", self.absolute_position())
            self.removed.append((self.pending[1], end + 1))
            self.pending = None

    def cut(self):
        self.feed(self.source)
        self.close()
        if self.pending is not None:
            self.removed.append((self.pending[1], len(self.source)))
        preserved = []
        previous = 0
        for start, end in sorted(self.removed):
            if previous < start:
                preserved.append(self.source[previous:start])
            previous = max(previous, end)
        preserved.append(self.source[previous:])
        return "".join(preserved).encode("latin-1")


def scan(root, repair=False):
    clean = True
    for parent in list(root.iter()):
        for child in list(parent):
            if not isinstance(child.tag, str):
                continue
            name = child.tag.removeprefix(HTML)
            if (not child.tag.startswith(HTML) or blocked_element(name, child.attrib)
                    or name == "style" and not allowed_css(child.text or "")):
                clean = False
                if repair:
                    tail = child.tail or ""
                    siblings = list(parent)
                    previous = siblings.index(child)
                    if previous:
                        node = siblings[previous - 1]
                        node.tail = (node.tail or "") + tail
                    else:
                        parent.text = (parent.text or "") + tail
                    parent.remove(child)
                continue
            for key, value in list(child.attrib.items()):
                if blocked_attribute(key, value):
                    clean = False
                    if repair:
                        del child.attrib[key]
    return clean


def sanitize(data):
    original = html5lib.parse(data, scripting=True)
    if scan(original):
        return data
    try:
        preserved = SourceSpans(data).cut()
    except (AssertionError, ValueError):
        preserved = data
    tree = html5lib.parse(preserved, scripting=True)
    if scan(tree):
        return preserved
    scan(tree, repair=True)
    reference = html5lib.serialize(tree, encoding="utf-8", inject_meta_charset=True,
                                   omit_optional_tags=False, quote_attr_values="always")
    # The repaired tree identifies text and markup that can survive. Use only
    # matching source spans, so the repair never inserts new markup.
    matches = SequenceMatcher(None, preserved, reference, autojunk=False).get_matching_blocks()
    result = b"".join(preserved[i:i + length] for i, _, length in matches)
    if not scan(html5lib.parse(result, scripting=True)):
        raise ValueError("Could not preserve a safe HTML document")
    return result


def main():
    target = Path(sys.argv[1]).resolve(strict=True)
    original = target.read_bytes()
    cleaned = sanitize(original)
    if cleaned == original:
        return
    path = None
    try:
        with NamedTemporaryFile(dir=target.parent, delete=False) as stream:
            path = Path(stream.name)
            os.fchmod(stream.fileno(), target.stat().st_mode & 0o777)
            stream.write(cleaned)
        path.replace(target)
    finally:
        if path is not None:
            path.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
