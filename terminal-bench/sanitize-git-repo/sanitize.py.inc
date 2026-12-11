from pathlib import Path
import re
import subprocess

replacements = [
    (rb"(?<![A-Z0-9])(?:AKIA|ASIA)[A-Z0-9]{16}(?![A-Z0-9])", b"PLACEHOLDER_ACCESS"),
    (rb"(?<![A-Za-z0-9])(?:gh[oprsu]_[A-Za-z0-9]{24,255}|github_pat_[A-Za-z0-9_]{40,255})\b",
     b"PLACEHOLDER_GITHUB"),
    (rb"(?<![A-Za-z0-9])hf_[A-Za-z0-9]{24,128}\b", b"PLACEHOLDER_HF"),
]
aws_secret = re.compile(rb"(?im)\b(?:AWS_SECRET_ACCESS_KEY|aws_secret_access_key)\b[\"']?\]?[ \t]*[:=][ \t]*[\"']?([A-Za-z0-9/+=]{40})(?![A-Za-z0-9/+=])")

def redact(data):
    # Keep the original assignment, quoting and layout.
    data = aws_secret.sub(
        lambda m: m[0][:(m.start(1) - m.start())] + b"PLACEHOLDER_SECRET", data
    )
    for pattern, placeholder in replacements:
        data = re.sub(pattern, placeholder, data)
    return data

paths = subprocess.check_output(["git", "ls-files", "-z"]).split(b"\0")
for encoded in paths:
    if not encoded:
        continue
    path = Path(encoded.decode("utf-8", errors="surrogateescape"))
    if path.is_symlink() or not path.is_file():
        continue
    original = path.read_bytes()
    sanitized = redact(original)
    if sanitized != original:
        path.write_bytes(sanitized)
