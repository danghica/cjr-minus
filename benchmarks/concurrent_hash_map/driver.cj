import std.time.MonoTime
import std.convert.*

// MAP_IMPLEMENTATION

func number(x: ?Int64): Int64 {
    x ?? 0
}

func write(m: Table<Int64, Int64>, key: Int64, first: Int64, n: Int64): Int64 {
    var total = 0
    for (i in 0..n) {
        total += number(m.add(key, first + 2 * i))
    }
    total
}

func workload(name: String, n: Int64): (Int64, Int64) {
    if (name == "baseline") { return (0, 0) }
    let m = makeTable<Int64, Int64>()
    var total = 0
    if (name == "lookup") {
        m.add(0, 7)
        for (i in 0..n) {
            total += number(m.get(i % 2))
        }
    } else if (name == "grow") {
        for (i in 0..n) {
            total += number(m.add(i, i + 1))
        }
        for (i in 0..n) {
            total += (i + 1) * number(m.get(i))
        }
    } else {
        let other: Int64 = if (name == "hot") { 0 } else { 1 }
        if (name == "serial") {
            total = write(m, 0, 1, n) + write(m, other, 2, n)
        } else {
            let left = spawn { write(m, 0, 1, n) }
            let right = spawn { write(m, other, 2, n) }
            total = left.get() + right.get()
        }
        total += number(m.get(0))
        if (other != 0) {
            total += number(m.get(other))
        }
    }
    (total, m.size)
}

main(args: Array<String>) {
    let name = args[0]
    let n = Int64.parse(args[1])
    let batch = Int64.parse(args[2])
    let samples = Int64.parse(args[3])
    let (sum, count) = workload(name, n)
    for (sample in 0..(samples + 1)) {
        let start = MonoTime.now()
        for (_ in 0..batch) {
            let (x, y) = workload(name, n)
            if (x != sum || y != count) { throw Exception("inconsistent map result") }
        }
        let ns = (MonoTime.now() - start).toNanoseconds()
        if (sample > 0) { println("${ns},${sum},${count}") }
    }
}
