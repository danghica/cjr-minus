import std.collection.concurrent.ConcurrentHashMap

type Table = ConcurrentHashMap<Int64, Int64>

func makeTable(): Table {
    Table(2, concurrencyLevel: 2)
}
