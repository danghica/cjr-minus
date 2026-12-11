
func printRow(events: Array<(Int64, Int64)>, label: String, first: Int64, last: Int64,
              target: Int64): Unit {
    var count: Int64 = 0
    for ((day, severity) in events) {
        count = countLogEvent(LogCountArgs(count, day, severity, first, last, target))
    }
    println("${label},${count}")
}

main(): Unit {
    let contents = String.fromUtf8(File.readFrom("events.csv"))
    let lines = contents.split("\n", removeEmpty: true)
    let events = Array<(Int64, Int64)>(lines.size, {i =>
        let fields = lines[i].split(",")
        (Int64.parse(fields[0]), Int64.parse(fields[1]))
    })
    println("period,severity,count")
