// Native integer and generic regressions, including iteration across a partially
// migrated table. Run separately from the timed binary.
func expect(ok: Bool, label: String) {
    if (!ok) { throw Exception("extraction mismatch: " + label) }
}

func checkWriters() {
    let m = makeTable<Int64, Int64>()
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

class Payload {
    Payload(let text: String) {}
}

func checkGenerics() {
    // Distinct key/value types, including values with no default constructor.
    let m = makeTable<String, Payload>()
    expect(m.get("missing").isNone() && !m.contains("missing"), "generic absence")
    expect(m.replace("missing", Payload("unused")).isNone(), "generic absent replace")
    expect(m.remove("missing").isNone(), "generic absent remove")
    for (i in 0..64) {
        let key = "key${i}"
        expect(m.add(key, Payload("value${i}")).isNone(), "generic insert")
    }
    expect(m.size == 64, "generic growth size")
    for (i in 0..64) {
        expect(m.get("key${i}").getOrThrow().text == "value${i}", "generic growth lookup")
    }
    expect(m.addIfAbsent("key1", Payload("unused")).getOrThrow().text == "value1", "generic existing")
    expect(m.replace("key1", Payload("changed")).getOrThrow().text == "value1", "generic replace")
    expect(m.entryView("key1", { view =>
        Some(Payload(view[0] + ":" + view[1].getOrThrow().text))
    }).getOrThrow().text == "key1:changed", "generic callback")
    expect(m.entryView("key1", { _ => None }).isNone() && !m.contains("key1"), "generic callback remove")
    let cursor = m.iterator()
    var count = 0
    while (let Some((key, value)) <- cursor.next()) {
        expect(m.get(key).getOrThrow().text == value.text, "generic iterator")
        count++
    }
    expect(count == 63 && cursor.next().isNone(), "generic exhausted")

    // Equal hashes must still distinguish unequal generic keys.
    let collisions = makeTableWithKeyOps<String, String>(
        { _: String => -1 }, { pair: (String, String) => pair[0] == pair[1] })
    for (key in ["alpha", "beta", "gamma", "delta"]) { collisions.add(key, key + "!") }
    expect(collisions.remove("beta") == Some("beta!"), "generic collision remove")
    expect(collisions.get("gamma") == Some("gamma!") && collisions.get("alpha") == Some("alpha!"),
        "generic collision persistence")

    // Explicit operations also admit keys without Hashable/Equatable conformance.
    let custom = makeTableWithKeyOps<Payload, Int64>(
        { key: Payload => key.text.hashCode() },
        { pair: (Payload, Payload) => pair[0].text == pair[1].text })
    custom.add(Payload("same"), 42)
    expect(custom.get(Payload("same")) == Some(42), "custom generic key equality")

    // A stored None is different from a missing key.
    let nested = makeTable<Int64, ?String>()
    expect(nested.add(1, None).isNone(), "nested option insert")
    expect(nested.get(1).isSome() && nested.get(1).getOrThrow().isNone(), "nested option present")
    expect(nested.get(2).isNone(), "nested option absent")
}

main() {
    checkGenerics()
    checkWriters()
    // Custom identity hashing also exercises negative hashes.
    let m = makeTableWithKeyOps<Int64, Int64>(
        { key: Int64 => key }, { pair: (Int64, Int64) => pair[0] == pair[1] })
    expect(m.isEmpty(), "empty")
    expect(m.add(-1, 30).isNone(), "first insert")
    expect(m.add(1, 10).isNone(), "insert")
    expect(m.add(0, 20).isNone(), "insert zero")
    expect(m.get(-1) == Some(30) && m.get(1) == Some(10) && m.get(0) == Some(20), "lookup")
    expect(m.addIfAbsent(1, 99) == Some(10), "existing key")
    expect(m.replace(1, 11) == Some(10), "replace")
    expect(m.remove(-1) == Some(30) && !m.contains(-1), "remove")
    expect(m.entryView(9, { view => Some(view[0] * 10) }) == Some(90), "entry view")
    expect(m.add(2, 40).isNone() && m.add(3, 50).isNone(), "more inserts")
    expect(m.size == 5, "size")
    let cursor = m.iterator()
    for (kv in [(0, 20), (1, 11), (2, 40), (3, 50), (9, 90)]) {
        let item = cursor.next().getOrThrow()
        expect(item[0] == kv[0] && item[1] == kv[1], "iterator")
    }
    expect(cursor.next().isNone(), "exhausted")
    println("ok")
}
