"""Compare rule counts with Sjeng perft and check individual special-move successors."""
import json
from pathlib import Path
import os
import re
import subprocess
import tempfile

rules = [(re.compile(p), r) for p, r in json.loads(
    (Path(__file__).parent/"submission/re.json").read_text())]
engine = os.environ.get("SJENG", "/System/Applications/Chess.app/Contents/Resources/sjeng.ChessEngine")
cases = [
    ("start", "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -", [], [], 0),
    ("published three escapes", "rnb1k1nr/p2p1ppp/3B4/1p1NPN1P/6P1/3P1Q2/P1P5/q4Kb1 w kq -",
     ["rnb1k1nr/p2p1ppp/3B4/1p1NPN1P/6P1/3P1Q2/P1P1K3/q5b1 b kq -",
      "rnb1k1nr/p2p1ppp/3B4/1p1NPN1P/6P1/3P1Q2/P1P3K1/q5b1 b kq -",
      "rnb1k1nr/p2p1ppp/3B4/1p1NPN1P/6P1/3P4/P1P5/q2Q1Kb1 b kq -"], [], 0),
    ("both castles", "r3k2r/8/8/8/8/8/8/R3K2R w KQkq -",
     ["r3k2r/8/8/8/8/8/8/R4RK1 b kq -","r3k2r/8/8/8/8/8/8/2KR3R b kq -",
      "R3k2r/8/8/8/8/8/8/4K2R b Kk -"], [], 0),
    ("castle through attack", "k4r2/8/8/8/8/8/8/4K2R w K -", [],
     ["k4r2/8/8/8/8/8/8/5RK1 b - -"], 0),
    ("legal en passant", "k7/8/8/3pP3/8/8/8/4K3 w - d6", ["k7/8/3P4/8/8/8/8/4K3 b - -"], [], 0),
    ("en passant uncovers rook", "k3r3/8/8/3pP3/8/8/8/4K3 w - d6", [],
     ["k3r3/8/3P4/8/8/8/8/4K3 b - -"], 0),
    ("queen promotion", "7k/P7/8/8/8/8/8/4K3 w - -", ["Q6k/8/8/8/8/8/8/4K3 b - -"], [], 3),
    ("checkmate", "8/8/8/8/8/2k5/1q6/K7 w - -", [], [], 0),
    ("stalemate", "8/8/8/8/8/1k6/2q5/K7 w - -", [], [], 0),
]
with tempfile.TemporaryDirectory() as tmp:
    for name, fen, required, forbidden, underpromotions in cases:
        full = fen + " 0 1"
        result = full
        for pattern, replacement in rules:
            result = pattern.sub(replacement, result)
        moves = [" ".join(line.split()[:4]) for line in result.splitlines()]
        run = subprocess.run([engine], cwd=tmp, input=f"force\nsetboard {full}\nperft 1\nquit\n",
                             text=True, capture_output=True, check=True)
        count = int(re.search(r"Raw nodes for depth 1: (\d+)", run.stdout)[1]) - underpromotions
        assert len(set(moves)) == len(moves) == count, (name, count, moves)
        assert set(required) <= set(moves) and not set(forbidden).intersection(moves), (name, moves)
        print(f"{name}: {count} distinct legal successors expected; count and designated FEN checks passed.")
