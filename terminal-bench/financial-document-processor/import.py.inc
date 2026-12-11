import csv
from decimal import Decimal
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

amount_pattern = re.compile(r"(?<![\w.])[-+]?(?:\d{1,3}(?:[ ,.]\d{3})+|\d+)(?:[.,]\d{1,2})?(?![\w.])")
total_pattern = re.compile(r"^\s*(?:grand\s*total|total(?:\s*price|\s+amount)?)(?![a-z])", re.I)
due_pattern = re.compile(r"^\s*(?:amount\s+due|balance\s+due)(?![a-z])", re.I)
tax_pattern = re.compile(r"^\s*(?:total\s+)?(?:vat|gst|tax)(?![a-z]|\s*(?:id|number|rate|\[))", re.I)
invoice_pattern = re.compile(r"^\s*(?:tax\s+)?invoice(?:\s*(?:no|number|#|date|$))", re.I | re.M)

def read_document(path):
    if path.suffix.lower() == ".pdf":
        text = subprocess.check_output(["pdftotext", "-layout", path, "-"], text=True)
        if text.strip():
            return text
        with TemporaryDirectory() as directory:
            prefix = Path(directory) / "page"
            subprocess.run(["pdftoppm", "-r", "240", "-png", path, prefix], check=True)
            return "\n".join(ocr(page) for page in sorted(Path(directory).glob("*.png")))
    return ocr(path)

def ocr(path):
    return subprocess.check_output(["tesseract", path, "stdout", "--psm", "6"], text=True,
                                   stderr=subprocess.DEVNULL)

def numbers(line):
    for match in amount_pattern.finditer(line):
        if line[match.end():].lstrip().startswith("%"):
            continue
        digits = match[0].replace(" ", "")
        last = max(digits.rfind("."), digits.rfind(","))
        if last >= 0 and len(digits) - last <= 3:
            digits = re.sub(r"[.,]", "", digits[:last]) + "." + digits[last + 1:]
        else:
            digits = re.sub(r"[.,]", "", digits)
        yield Decimal(digits)

def fields(text):
    rows = text.splitlines()
    totals = []
    amounts_due = []
    taxes = []
    for i, line in enumerate(rows):
        for pattern, target in ((total_pattern, totals), (due_pattern, amounts_due), (tax_pattern, taxes)):
            match = pattern.match(line)
            if match is None:
                continue
            values = list(numbers(line[match.end():]))
            if not values and i + 1 < len(rows) and re.fullmatch(r"[\s$€£,\.\d]+", rows[i + 1]):
                values = list(numbers(rows[i + 1]))
            if values:
                target.append(values)
    if not totals and not amounts_due:
        raise ValueError("Invoice has no readable total")
    total = (totals or amounts_due)[-1]
    tax = taxes[-1][-1] if taxes else total[-2] if len(total) == 3 else Decimal(0)
    return total[-1], tax

def main():
    root = Path("/app")
    invoices = root / "invoices"
    other = root / "other"
    invoices.mkdir(exist_ok=True)
    other.mkdir(exist_ok=True)
    plans = []
    for path in sorted((root / "documents").iterdir()):
        text = read_document(path)
        plans.append((path, invoices, fields(text)) if invoice_pattern.search(text) else (path, other, None))
    if any((directory / path.name).exists() for path, directory, _ in plans):
        raise ValueError("Input filename collides with an existing destination")
    with (invoices / "summary.csv").open("w", newline="", encoding="utf-8") as summary:
        table = csv.writer(summary)
        table.writerow(["filename", "total_amount", "vat_amount"])
        all_total = all_vat = Decimal(0)
        for path, target, amounts in plans:
            path.rename(target / path.name)
            if amounts is not None:
                total, vat = amounts
                table.writerow([path.name, f"{total:.2f}", f"{vat:.2f}"])
                all_total += total
                all_vat += vat
        table.writerow(["total", f"{all_total:.2f}", f"{all_vat:.2f}"])

if __name__ == "__main__":
    main()
