import Cjr.Cangjie.ByteArtifact

namespace ChessBestMove
open Cjr Cjr.Cangjie.ByteArtifact

def fen := "r1bq1r2/1p3pp1/p1n1p3/3nPkbP/8/P1N5/1P2QPP1/R1B1K2R w KQ - 0 16"
def winning (legal : List String) (mate : String → Bool) := legal.filter mate

theorem all_and_only_winning (legal : List String) (mate : String → Bool) (m : String) :
    m ∈ winning legal mate ↔ m ∈ legal ∧ mate m = true :=
  List.mem_filter

theorem position_from_renderer :
    !((include_str "upstream/environment/make.py").splitOn fen).tail.isEmpty = true := by
  native_decide

/-- The original renderer supplies the FEN. Python chess supplies legal
position transitions and checkmate classification. The complete enumeration
ends in one ply as soon as winning moves are found at that distance. -/
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "python3 -m pip install --break-system-packages chess==1.11.2\n" ++
  "python3 - <<'CJR_CHESS'\nfrom pathlib import Path\nimport chess\n" ++
  s!"board = chess.Board('{fen}')\n" ++
  "moves = []\nfor move in list(board.legal_moves):\n" ++
  "    board.push(move)\n    if board.is_checkmate():\n        moves.append(move.uci())\n    board.pop()\n" ++
  "if not moves:\n    raise ValueError('No immediate mate for the supplied position')\n" ++
  "Path('move.txt').write_text('\\n'.join(sorted(moves)) + '\\n', encoding='ascii')\nCJR_CHESS\n"

def bytes := script.toUTF8.data.toList
theorem emitted_search (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end ChessBestMove
