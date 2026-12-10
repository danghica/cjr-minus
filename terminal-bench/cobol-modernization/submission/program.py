"""Process the first fixed-width transaction in src/INPUT.DAT, as BOOKFORUM does."""
from pathlib import Path

BASE = Path(__file__).resolve().parent


def records(data, width):
    if len(data) % width:
        raise ValueError(f"partial record of width {width}")
    return [data[i:i+width] for i in range(0, len(data), width)]


def transfer(accounts, books, log, request):
    if len(request) < 22:
        return accounts, books, log
    buyer, seller, book, field = request[:4], request[4:8], request[8:12], request[12:22]
    amount = int(field)
    rows, stock = records(accounts, 34), records(books, 28)
    ids = {r[:4] for r in rows}
    if not ({buyer, seller} <= ids and any(r[:4] == book and r[24:28] == seller for r in stock)):
        return accounts, books, log
    balances = []
    for row in rows:
        key = row[:4]
        if key in (buyer, seller):
            balance = int(row[24:])
            if key == buyer:
                balance = abs(balance - amount) % 10**10
            if key == seller:
                balance = (balance + amount) % 10**10
            row = row[:24] + f"{balance:010d}".encode("ascii")
        balances.append(row)
    owners = [r[:24] + buyer if r[:4] == book else r for r in stock]
    return b"".join(balances), b"".join(owners), log + book + f"{amount:010d}".encode() + seller + buyer


if __name__ == "__main__":
    paths = [BASE/"data"/f"{name}.DAT" for name in ("ACCOUNTS", "BOOKS", "TRANSACTIONS")]
    before = tuple(p.read_bytes() for p in paths)
    after = transfer(*before, (BASE/"src/INPUT.DAT").read_bytes())
    for p, old, new in zip(paths, before, after):
        if new != old:
            p.write_bytes(new)
