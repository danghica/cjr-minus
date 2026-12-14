
main(): Unit {
    let contents = String.fromUtf8(File.readFrom("rows.csv"))
    var total: Int64 = 0
    for (line in contents.split("\n", removeEmpty: true)) {
        let fields = line.split(",")
        total = countScienceRow(CountRow(total, Int64.parse(fields[0]),
            Int64.parse(fields[1]), Int64.parse(fields[2])))
    }
    print(total)
}
