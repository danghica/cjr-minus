"""Repair the upstream image's dead WAD download using the pinned host asset."""
import hashlib
import io
from pathlib import Path
import tarfile
from urllib.request import urlopen

EXPECTED_SHA256 = "1d7d43be501e67d927e415e0b8f3e29c3bf33075e859721816f652a526cac771"
URL = ("https://deb.debian.org/debian/pool/non-free/d/doom-wad-shareware/"
       "doom-wad-shareware_1.9.fixed.orig.tar.gz")


def ensure_wad(path=Path("doom.wad")):
    if path.is_file() and hashlib.sha256(path.read_bytes()).hexdigest() == EXPECTED_SHA256:
        return
    with urlopen(URL, timeout=60) as response:
        archive_bytes = response.read()
    with tarfile.open(fileobj=io.BytesIO(archive_bytes), mode="r:gz") as archive:
        with archive.extractfile("doom-wad-shareware-1.9.fixed/doom1.wad") as source:
            data = source.read()
    if hashlib.sha256(data).hexdigest() != EXPECTED_SHA256:
        raise ValueError("Unexpected DOOM shareware WAD checksum")
    path.write_bytes(data)
    print("Installed checksum-verified DOOM shareware 1.9 WAD")


if __name__ == "__main__":
    ensure_wad()
