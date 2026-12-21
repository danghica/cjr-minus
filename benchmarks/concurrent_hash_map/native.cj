import std.collection.concurrent.ConcurrentHashMap

type Table<K, V> = ConcurrentHashMap<K, V>

func makeTable<K, V>(): Table<K, V> where K <: Hashable & Equatable<K> {
    Table<K, V>(16, concurrencyLevel: 16)
}
