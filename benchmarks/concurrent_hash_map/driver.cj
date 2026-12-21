import std.time.MonoTime
import std.convert.*
import std.sync.Barrier

// MAP_IMPLEMENTATION

func number(x: ?Int64): Int64 {
    x ?? 0
}

func write(m: BenchTable, key: Int64, first: Int64, n: Int64, step: Int64): Int64 {
    var total = 0
    for (i in 0..n) {
        total += number(m.add(key, first + step * i))
    }
    total
}

// Strong scaling: the *total* number of updates stays n as workers increases.
// Worker w writes w+1, w+1+workers, ...; together they write exactly 1..n.
func scaledWorkload(name: String, n: Int64, workers: Int64): (Int64, Int64) {
    let m = makeBenchTable()
    let runWorker = { worker: Int64 =>
        let count = n / workers + if (worker < n % workers) { 1 } else { 0 }
        let key = if (name == "hot-scale") { 0 } else { worker }
        write(m, key, worker + 1, count, workers)
    }
    var total = 0
    if (name == "serial-scale") {
        for (worker in 0..workers) { total += runWorker(worker) }
    } else {
        // Block, rather than spin, until every worker and the parent is ready.
        // This also works when there are more tasks than scheduler processors.
        let start = Barrier(workers + 1)
        let jobs = Array(workers, { worker: Int64 => spawn {
            start.wait()
            runWorker(worker)
        } })
        start.wait()
        for (job in jobs) { total += job.get() }
    }
    let keys = if (name == "hot-scale") { 1 } else if (workers < n) { workers } else { n }
    for (key in 0..keys) { total += number(m.get(key)) }
    (total, m.size)
}

func workload(name: String, n: Int64, workers: Int64): (Int64, Int64) {
    if (name == "baseline") { return (0, 0) }
    if (name == "serial-scale" || name == "split-scale" || name == "hot-scale") {
        return scaledWorkload(name, n, workers)
    }
    let m = makeBenchTable()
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
            total = write(m, 0, 1, n, 2) + write(m, other, 2, n, 2)
        } else {
            let left = spawn { write(m, 0, 1, n, 2) }
            let right = spawn { write(m, other, 2, n, 2) }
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
    let workers = if (args.size > 4) { Int64.parse(args[4]) } else { 2 }
    if (n < 1 || batch < 1 || samples < 1 || workers < 1) {
        throw IllegalArgumentException("sizes, batches, samples and workers must be positive")
    }
    let (sum, count) = workload(name, n, workers)
    for (sample in 0..(samples + 1)) {
        let start = MonoTime.now()
        for (_ in 0..batch) {
            let (x, y) = workload(name, n, workers)
            if (x != sum || y != count) { throw Exception("inconsistent map result") }
        }
        let ns = (MonoTime.now() - start).toNanoseconds()
        if (sample > 0) { println("${ns},${sum},${count}") }
    }
}
