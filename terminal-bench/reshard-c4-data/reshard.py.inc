import shutil
from pathlib import Path
import tarfile
from tempfile import TemporaryDirectory

FANOUT = MAX_FANOUT
PART_LIMIT = MAX_PART_BYTES

def part_path(i, depth):
    digits = []
    for _ in range(depth):
        i, remainder = divmod(i, FANOUT)
        digits.append(f"{remainder:02}")
    if i:
        raise ValueError("Archive digit overflow")
    return Path(*reversed(digits))

def install_tree(staged, output, work):
    backup = work / "previous"
    if output.exists():
        output.rename(backup)
        try:
            staged.rename(output)
        except OSError:
            backup.rename(output)
            raise
    else:
        staged.rename(output)

def compress(source, destination):
    if not source.is_dir():
        raise ValueError("Input must be a directory")
    if destination == source or source in destination.parents:
        raise ValueError("Output must be outside the input tree")
    if destination.exists() and (not destination.is_dir() or any(destination.iterdir())):
        raise ValueError("Output must be a new or empty directory")
    destination.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix=".reshard-", dir=destination.parent) as d:
        work = Path(d)
        archive = work / "data.tar.gz"
        with tarfile.open(archive, "w:gz", compresslevel=1) as out:
            out.add(source, arcname=".")
        count = (archive.stat().st_size + PART_LIMIT - 1) // PART_LIMIT
        depth, limit = 1, FANOUT
        while count > limit:
            depth, limit = depth + 1, limit * FANOUT
        target = work / "packed"
        (target / "parts").mkdir(parents=True)
        with archive.open("rb") as data:
            for i in range(count):
                piece = target / "parts" / part_path(i, depth)
                piece.parent.mkdir(parents=True, exist_ok=True)
                piece.write_bytes(data.read(PART_LIMIT))
        (target / "layout").write_text(f"{count} {depth}\n", encoding="ascii")
        install_tree(target, destination, work)

def decompress(source):
    count, depth = map(int, (source / "layout").read_text(encoding="ascii").split())
    if count <= 0 or depth <= 0 or count > FANOUT ** depth:
        raise ValueError("Invalid archive layout")
    with TemporaryDirectory(prefix=".reshard-", dir=source.parent) as d:
        work = Path(d)
        archive = work / "data.tar.gz"
        with archive.open("wb") as output:
            for i in range(count):
                piece = source / "parts" / part_path(i, depth)
                with piece.open("rb") as contents:
                    shutil.copyfileobj(contents, output)
        restored = work / "restored"
        restored.mkdir()
        with tarfile.open(archive, "r:gz") as packed:
            packed.extractall(restored, filter="data")
        install_tree(restored, source, work)
