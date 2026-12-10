"""Replay the upstream PGNs and compare every white successor against Sjeng 11.2."""
import ast
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

here = Path(__file__).resolve().parent
engine = os.environ.get("SJENG", "/System/Applications/Chess.app/Contents/Resources/sjeng.ChessEngine")
rules = [(re.compile(p), r) for p, r in json.loads((here/"submission/re.json").read_text())]
start = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -"
files = "abcdefgh"
squares = [f+str(r) for r in range(8,0,-1) for f in files]
def expand(text):
    out = re.sub(r"\d", lambda m: "."*int(m[0]), text.replace("/",""))
    assert len(out)==64
    return dict(zip(squares,out))
def compress(board):
    rows = ["".join(board[s] for s in squares[i:i+8]) for i in range(0,64,8)]
    return "/".join(re.sub(r"\.+",lambda m:str(len(m[0])),row) for row in rows)
def engine_moves(tmp,fen,moves):
    full = fen+" 0 1"
    commands = ["force","confirm_moves","setboard "+full,"perft 1"]
    for m in moves:
        commands.extend(["setboard "+full,m])
    out = subprocess.run([engine],input="\n".join(commands+["quit",""]),cwd=tmp,
                         capture_output=True,text=True,check=True).stdout
    count = int(re.search(r"Raw nodes for depth 1: (\d+)",out)[1])
    results = {}
    for m in re.finditer(r"Sjeng: Legal move: (\w+)\s*\n(.*?)(?=Sjeng:|\Z)",out,re.DOTALL):
        rows = re.findall(r"^\s*[1-8] \|([^\n]+)\|\s*$",m[2],re.MULTILINE)[:8]
        cells = [c.strip() for row in rows for c in row.split("|")]
        assert len(cells)==64,(m[1],len(cells))
        board = dict(zip(squares,[c[-1].lower() if c.startswith("*") else (c or ".") for c in cells]))
        results[m[1]] = compress(board)
    return count, results

def after(fen,move,placement):
    board,side,rights,_ = fen.split()
    pos=expand(board)
    a,b=move[:2],move[2:4]
    piece=pos[a]
    if piece.upper()=="K":
        for c in ("KQ" if side=="w" else "kq"):
            rights=rights.replace(c,"")
    for sq,c in {"a1":"Q","h1":"K","a8":"q","h8":"k"}.items():
        if sq in [a,b]:
            rights=rights.replace(c,"")
    ep=a[0]+str((int(a[1])+int(b[1]))//2) if piece.upper()=="P" and abs(int(a[1])-int(b[1]))==2 else "-"
    return f"{placement} {'b' if side=='w' else 'w'} {rights or '-'} {ep}"
def uci(old,new):
    base=expand(old)
    dest=expand(new)
    removed=[s for s in squares if base[s].isupper() and dest[s]!=base[s]]
    if len(removed)==2 and base.get("e1")=="K" and "e1" in removed:
        return "e1"+("g1" if dest["g1"]=="K" else "c1")
    assert len(removed)==1, (old,new)
    a=removed[0]
    b,=[s for s in squares if dest[s].isupper() and dest[s]!=base[s]]
    return a+b+("q" if base[a]=="P" and b[1]=="8" else "")
def move_candidates(fen,san):
    placement,side,_,_=fen.split()
    s=san.rstrip("+#")
    if s in ("O-O","O-O-O"):
        rank="1" if side=="w" else "8"
        return ["e"+rank+("g" if s=="O-O" else "c")+rank]
    m=re.fullmatch(r"([KQRBN])?([a-h]?)([1-8]?)x?([a-h][1-8])(?:=([QRBN]))?",s)
    assert m,san
    p,ff,rr,t,promo=m.groups()
    p=p or "P"
    if side=="b": p=p.lower()
    return [a+t+(promo or "").lower() for a,v in expand(placement).items() if v==p and a!=t
            and (not ff or ff==a[0]) and (not rr or rr==a[1])
            and (p.upper()!="P" or ff or a[0]==t[0])]
def verify(tmp,fen):
    text=fen+" 0 1"
    for rule,repl in rules:
        text=rule.sub(repl,text)
    result=[" ".join(line.split()[:4]) for line in text.splitlines()]
    moves={uci(fen.split()[0],line.split()[0]):line for line in result}
    count,actual=engine_moves(tmp,fen,moves)
    assert len(moves)==len(result) and set(moves)==set(actual), (fen,moves.keys()-actual.keys())
    assert count==len(moves)+3*sum(len(m)==5 for m in moves), (fen,count,len(moves))
    for m,line in moves.items():
        assert line==after(fen,m,actual[m]), (fen,m,line,after(fen,m,actual[m]))
    return len(moves)

source=ast.parse((here/"tests/test_outputs.py").read_text())
with tempfile.TemporaryDirectory() as tmp:
    for node in source.body:
        if not isinstance(node,ast.FunctionDef): continue
        game=next((a.value.value for a in node.body if isinstance(a,ast.Assign)
                   and getattr(a.targets[0],"id",None)=="pgn"),None)
        if not game: continue
        body=re.sub(r"^\[[^\n]+\]\s*$","",game,flags=re.MULTILINE)
        san=[s for s in re.sub(r"\b\d+\.","",body).split() if s not in ("1-0","0-1","1/2-1/2","*")]
        fen=start
        positions=0
        compared=0
        for ply,s in enumerate(san):
            if ply%2==0:
                compared+=verify(tmp,fen)
                positions+=1
            _, legal=engine_moves(tmp,fen,move_candidates(fen,s))
            assert len(legal)==1,(fen,s,legal)
            move,placement=next(iter(legal.items()))
            fen=after(fen,move,placement)
        print(f"{node.name}: {len(san)} plies replayed; {positions} white-to-move positions; {compared} successor FENs matched.",flush=True)
