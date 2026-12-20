// Mirrors the integer map regression in TestRaces.lean, including iteration
// across a partially migrated table. Run separately from the timed binary.
func expect(ok: Bool, label: String) {
    if (!ok) { throw Exception("extraction mismatch: " + label) }
}

func checkWriters() {
    let m = makeTable()
    let a = spawn { m.addIfAbsent(0, 10) }
    let b = spawn { m.addIfAbsent(0, 20) }
    let first = a.get()
    let second = b.get()
    expect((first.isNone() && second == Some(10) && m.get(0) == Some(10)) ||
           (second.isNone() && first == Some(20) && m.get(0) == Some(20)), "one insert winner")

    let insert = { start: Int64 =>
        for (i in 0..128) {
            let key = start + i * 2
            expect(m.add(key, key * 3).isNone(), "concurrent insertion")
        }
    }
    let odd = spawn { insert(1) }
    let even = spawn { insert(2) }
    odd.get()
    even.get()
    expect(m.size == 257, "concurrent size")
    for (key in 1..257) {
        expect(m.get(key) == Some(key * 3), "concurrent growth")
    }
}

main() {
    checkWriters()
    let m = makeTable()
    expect(m.isEmpty(), "empty")
    expect(m.add(-1, 30).isNone(), "first insert")
    expect(m.add(1, 10).isNone(), "collision")
    expect(m.add(0, 20).isNone(), "growth")
    expect(m.get(-1) == Some(30) && m.get(1) == Some(10) && m.get(0) == Some(20), "lookup")
    expect(m.addIfAbsent(1, 99) == Some(10), "existing key")
    expect(m.replace(1, 11) == Some(10), "replace")
    expect(m.remove(-1) == Some(30) && !m.contains(-1), "remove")
    expect(m.entryView(9, { view => (true, view[0] * 10) }) == Some(90), "entry view")
    expect(m.add(2, 40).isNone() && m.add(3, 50).isNone(), "second growth")
    expect(m.size == 5, "size")
    let cursor = m.iterator()
    for (kv in [(0, 20), (1, 11), (9, 90), (2, 40), (3, 50)]) {
        let item = cursor.next().getOrThrow()
        expect(item[0] == kv[0] && item[1] == kv[1], "iterator")
    }
    expect(cursor.next().isNone(), "exhausted")
    println("ok")
}
