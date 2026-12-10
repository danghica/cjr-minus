"""Compile white move generation and king-safety filtering to ordered re.sub rules."""
import itertools
import json
from pathlib import Path

SQUARES = range(64)
ORTHOGONAL = [(0,1),(0,-1),(1,0),(-1,0)]
DIAGONAL = list(itertools.product((-1,1),repeat=2))
KING = ORTHOGONAL + DIAGONAL
KNIGHT = [(a,b) for a,b in itertools.product((-2,-1,1,2),repeat=2) if abs(a)+abs(b)==3]
ANY = r"[.KQRBNPkqrbnp]"
TARGET = r"[.qrbnp]"
EMPTY = r"\."


def step(s, dx, dy):
    x, y = s%8 + dx, s//8 + dy
    return y*8+x if 0 <= x < 8 and 0 <= y < 8 else None


def coord(s):
    return "abcdefgh"[s%8] + str(8-s//8)


def span(guards, lo, hi):
    parts = []
    for atom, run in itertools.groupby(guards.get(s, ANY) for s in range(lo,hi)):
        length = sum(1 for _ in run)
        parts.append(atom if length == 1 else f"{atom}{{{length}}}")
    return "".join(parts)


def attacks(square):
    """Enumerate the possible black attacks on a target, with empty ray interiors."""
    for steps, pieces, sliding in [(ORTHOGONAL,"[rq]",True),(DIAGONAL,"[bq]",True),
                                   (KNIGHT,"n",False),(KING,"k",False),
                                   ([(-1,-1),(1,-1)],"p",False)]:
        for dx,dy in steps:
            target = step(square,dx,dy)
            guards = {}
            while target is not None:
                yield {**guards,target:pieces}
                if not sliding:
                    break
                guards[target] = EMPTY
                target = step(target,dx,dy)


def generate():
    rules = []
    def add(p, r):
        rules.append([p,r])
    add(r"^([^ ]+) w ([KQkq-]+) (\S+) \d+ \d+$",r"@\1 \2 \3")
    add("/", "")
    for n in range(1,9):
        add(rf"{n}(?=[^ ]* )", "."*n)
    for flagset in itertools.product([False,True],repeat=4):
        rights = "".join(ch for ch,b in zip("KQkq",flagset) if b) or "-"
        expanded = "".join(ch if b else "-" for ch,b in zip("KQkq",flagset))
        add(f"^(@[^ ]+) {rights} ",rf"\1:{expanded}:")
    # A rule retains its input line and appends one independently labelled successor.
    def move(guards, writes, clear="", ep=None, next_ep="-", need="", unsafe=()):
        pre = "".join("(?!" + span(atk,0,max(atk)+1) + ")"
                      for square in unsafe for atk in attacks(square))
        pattern, output, group, first = [], [], 0, 0
        for index in sorted(writes):
            if first < index:
                group += 1
                pattern.append("("+span(guards,first,index)+")")
                output.append(rf"\g<{group}>")
            pattern.append(guards[index])
            output.append(writes[index])
            first = index+1
        if first < 64:
            group += 1
            pattern.append("("+span(guards,first,64)+")")
            output.append(rf"\g<{group}>")
        pattern.append(":"); output.append(":")
        for ch in "KQkq":
            group += 1
            pattern.append(f"({ch})" if ch in need else f"([{ch}-])")
            output.append("-" if ch in clear else rf"\g<{group}>")
        pattern.append(":"+(ep or r"(?:-|[a-h][36])")+"$")
        add("(?m)^@"+pre+"".join(pattern),r"\g<0>\n!"+"".join(output)+":"+next_ep)
    for src in SQUARES:
        for piece, directions, slide in [('K',KING,False),('N',KNIGHT,False),
                ('R',ORTHOGONAL,True),('B',DIAGONAL,True),('Q',KING,True)]:
            for dx,dy in directions:
                target = step(src,dx,dy)
                guards = {src:piece}
                while target is not None:
                    clear = ("KQ" if piece=="K" else {56:"Q",63:"K"}.get(src,"") if piece=="R" else "")
                    clear += {0:"q",7:"k"}.get(target,"")
                    move({**guards,target:TARGET},{src:".",target:piece},clear)
                    if not slide: break
                    guards[target] = EMPTY
                    target = step(target,dx,dy)
        if not 1 <= src//8 <= 6: continue
        target = src-8
        promoted = "Q" if target < 8 else "P"
        move({src:"P",target:EMPTY},{src:".",target:promoted})
        if src//8 == 6:
            move({src:"P",target:EMPTY,src-16:EMPTY},{src:".",src-16:"P"},next_ep=coord(target))
        for dx in (-1,1):
            target = step(src,dx,-1)
            if target is None: continue
            move({src:"P",target:"[qrbnp]"},{src:".",target:promoted},{0:"q",7:"k"}.get(target,""))
            if src//8 == 3:
                captured = target+8
                move({src:"P",target:EMPTY,captured:"p"},{src:".",target:"P",captured:"."},ep=coord(target))
    for kingside in [True,False]:
        dst,rook,transit,flag = (62,63,61,"K") if kingside else (58,56,59,"Q")
        guards = {60:"K",rook:"R",dst:EMPTY,transit:EMPTY}
        if not kingside: guards[57] = EMPTY
        move(guards,{60:".",rook:".",dst:"K",transit:"R"},"KQ",need=flag,unsafe=(60,transit))
    for king in SQUARES:
        for threat in attacks(king):
            guards = {**threat,king:"K"}
            add("(?m)^!"+span(guards,0,max(guards)+1)+r"[^\n]*\n?","")
    add(r"(?m)^@[^\n]*\n?","")
    add(r"\n+$","")
    add("(?m)^!"+r"(.{8})"*8+":", "/".join(rf"\g<{j}>" for j in range(1,9))+" b ")
    for n in reversed(range(1,9)):
        add(r"\."+"{"+str(n)+"}",str(n))
    for flagset in itertools.product([False,True],repeat=4):
        full = "".join(ch if b else "-" for ch,b in zip("KQkq",flagset))
        rights = full.replace("-","") or "-"
        add(" b "+full+":"," b "+rights+" ")
    add(r"(?m)^(.+)$",r"\1 0 1")
    return rules


if __name__ == "__main__":
    Path("re.json").write_text(json.dumps(generate(),separators=(",",":")))
