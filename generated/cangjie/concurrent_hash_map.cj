// Generated from Cjr.Concurrent.Examples.ConcurrentHashMap by ExtractMap.lean
import std.sync.Mutex

type Head<K, V> = (Array<Bucket<K, V>>, Int64, Array<Bucket<K, V>>, Int64)

class Node<K, V> {
    Node(let hash: Int64, let key: K, let value: V, let tail: ?Node<K, V>) {}
}

func emptyChain<K, V>(): ?Node<K, V> { None }

class Bucket<K, V> {
    Bucket(let f0: Mutex, var f1: (Bool, ?Node<K, V>)) {}
}

class Table<K, V> {
    Table(let f0: Mutex, var f1: Head<K, V>, var f2: Int64, let f3: Array<Mutex>,
        let f4: Int64, let f5: (K) -> Int64, let f6: ((K, K)) -> Bool) {}

    func get(key: K): ?V {
        let getArgs = (this, key)
        let readHash = getArgs[0].f5(getArgs[1])
        let readTable = synchronized(getArgs[0].f0) {
            getArgs[0].f1
        }
        let readSnapshot = synchronized(readTable[0][(readHash & readTable[1])].f0) {
            readTable[0][(readHash & readTable[1])].f1
        }
        func findEntry(scan: ?Node<K, V>): ?V {
            if (scan.isSome()) {
                if (if ((scan.getOrThrow().hash == readHash)) {
                    getArgs[0].f6((getArgs[1], scan.getOrThrow().key))
                } else {
                    false
                }) {
                    Some(scan.getOrThrow().value)
                } else {
                    findEntry(scan.getOrThrow().tail)
                }
            } else {
                None<V>
            }
        }
        findEntry(if (readSnapshot[0]) {
            readSnapshot[1]
        } else {
            (synchronized(readTable[2][(readHash & readTable[3])].f0) {
                readTable[2][(readHash & readTable[3])].f1
            })[1]
        })
    }

    func add(key: K, value: V): ?V {
        let writeArgs = (this, key, value)
        let writeHash = writeArgs[0].f5(writeArgs[1])
        let writeResult = synchronized(writeArgs[0].f3[(writeHash & (writeArgs[0].f4 - 1))]) {
            let writeTable = synchronized(writeArgs[0].f0) {
                writeArgs[0].f1
            }
            let writeIndex = (writeHash & writeTable[1])
            let writeBucket = writeTable[0][writeIndex]
            let editResult = { =>
                func editChain(node: ?Node<K, V>): (?Node<K, V>, ?V, ?V, Int64) {
                    if (node.isSome()) {
                        if (if ((node.getOrThrow().hash == writeHash)) {
                            writeArgs[0].f6((writeArgs[1], node.getOrThrow().key))
                        } else {
                            false
                        }) {
                            let oldValue: ?V = Some(node.getOrThrow().value)
                            let newValue: ?V = { =>
                                let oldOption: ?V = oldValue
                                Some(writeArgs[2])
                            }()
                            if (newValue.isSome()) {
                                (Some(Node<K, V>(writeHash, writeArgs[1], newValue.getOrThrow(), node.getOrThrow().tail)), oldValue, newValue, 0)
                            } else {
                                (node.getOrThrow().tail, oldValue, newValue, -1)
                            }
                        } else {
                            let editedTail = editChain(node.getOrThrow().tail)
                            (Some(Node<K, V>(node.getOrThrow().hash, node.getOrThrow().key, node.getOrThrow().value, editedTail[0])), editedTail[1], editedTail[2], editedTail[3])
                        }
                    } else {
                        let newValue: ?V = { =>
                            let oldOption: ?V = None<V>
                            Some(writeArgs[2])
                        }()
                        if (newValue.isSome()) {
                            (Some(Node<K, V>(writeHash, writeArgs[1], newValue.getOrThrow(), emptyChain<K, V>())), None<V>, newValue, 1)
                        } else {
                            (emptyChain<K, V>(), None<V>, None<V>, 0)
                        }
                    }
                }
                editChain({ =>
                    let beforeMigration = synchronized(writeBucket.f0) {
                        writeBucket.f1
                    }
                    if (beforeMigration[0]) {
                        beforeMigration[1]
                    } else {
                        let migratedChain = { =>
                            func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                if (sourceNode.isSome()) {
                                    let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                    if (((sourceNode.getOrThrow().hash & writeTable[1]) == writeIndex)) {
                                        Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                    } else {
                                        filteredTail
                                    }
                                } else {
                                    emptyChain<K, V>()
                                }
                            }
                            filterBucket((synchronized(writeTable[2][(writeIndex & writeTable[3])].f0) {
                                writeTable[2][(writeIndex & writeTable[3])].f1
                            })[1])
                        }()
                        synchronized(writeBucket.f0) {
                            writeBucket.f1 = (true, migratedChain)
                        }
                        migratedChain
                    }
                }())
            }()
            if ((editResult[3] == 0)) {
                synchronized(writeBucket.f0) {
                    writeBucket.f1 = (true, editResult[0])
                }
            } else {
                synchronized(writeArgs[0].f0) {
                    synchronized(writeBucket.f0) {
                        writeBucket.f1 = (true, editResult[0])
                    }
                    writeArgs[0].f2 = (writeArgs[0].f2 + editResult[3])
                }
            }
            editResult
        }
        if ((writeResult[3] == 1)) {
            if (synchronized(writeArgs[0].f0) {
                (((writeArgs[0].f1)[1] + 2) <= writeArgs[0].f2)
            }) {
                func lockStripes(stripeIndex: Int64): Unit {
                    if ((writeArgs[0].f4 <= stripeIndex)) {
                        let retiring = synchronized(writeArgs[0].f0) {
                            writeArgs[0].f1
                        }
                        if (synchronized(writeArgs[0].f0) {
                            ((retiring[1] + 2) <= writeArgs[0].f2)
                        }) {
                            let grownCapacity = ((retiring[1] + 1) * 2)
                            var migrationIndex = 0
                            while ((migrationIndex <= retiring[1])) {
                                let beforeMigration = synchronized(retiring[0][migrationIndex].f0) {
                                    retiring[0][migrationIndex].f1
                                }
                                if (beforeMigration[0]) {
                                    beforeMigration[1]
                                } else {
                                    let migratedChain = { =>
                                        func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                            if (sourceNode.isSome()) {
                                                let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                                if (((sourceNode.getOrThrow().hash & retiring[1]) == migrationIndex)) {
                                                    Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                                } else {
                                                    filteredTail
                                                }
                                            } else {
                                                emptyChain<K, V>()
                                            }
                                        }
                                        filterBucket((synchronized(retiring[2][(migrationIndex & retiring[3])].f0) {
                                            retiring[2][(migrationIndex & retiring[3])].f1
                                        })[1])
                                    }()
                                    synchronized(retiring[0][migrationIndex].f0) {
                                        retiring[0][migrationIndex].f1 = (true, migratedChain)
                                    }
                                    migratedChain
                                }
                                migrationIndex = (migrationIndex + 1)
                            }
                            let grownBuckets = Array<Bucket<K, V>>(grownCapacity, { _ => Bucket<K, V>(Mutex(), (false, emptyChain<K, V>())) })
                            synchronized(writeArgs[0].f0) {
                                writeArgs[0].f1 = (grownBuckets, (grownCapacity - 1), retiring[0], retiring[1])
                            }
                        } else {
                            ()
                        }
                    } else {
                        synchronized(writeArgs[0].f3[stripeIndex]) {
                            lockStripes((stripeIndex + 1))
                        }
                    }
                }
                lockStripes(0)
            } else {
                ()
            }
        } else {
            ()
        }
        writeResult[1]
    }

    func addIfAbsent(key: K, value: V): ?V {
        let writeArgs = (this, key, value)
        let writeHash = writeArgs[0].f5(writeArgs[1])
        let writeResult = synchronized(writeArgs[0].f3[(writeHash & (writeArgs[0].f4 - 1))]) {
            let writeTable = synchronized(writeArgs[0].f0) {
                writeArgs[0].f1
            }
            let writeIndex = (writeHash & writeTable[1])
            let writeBucket = writeTable[0][writeIndex]
            let editResult = { =>
                func editChain(node: ?Node<K, V>): (?Node<K, V>, ?V, ?V, Int64) {
                    if (node.isSome()) {
                        if (if ((node.getOrThrow().hash == writeHash)) {
                            writeArgs[0].f6((writeArgs[1], node.getOrThrow().key))
                        } else {
                            false
                        }) {
                            let oldValue: ?V = Some(node.getOrThrow().value)
                            let newValue: ?V = { =>
                                let oldOption: ?V = oldValue
                                if (oldOption.isSome()) {
                                    oldOption
                                } else {
                                    Some(writeArgs[2])
                                }
                            }()
                            if (newValue.isSome()) {
                                (Some(Node<K, V>(writeHash, writeArgs[1], newValue.getOrThrow(), node.getOrThrow().tail)), oldValue, newValue, 0)
                            } else {
                                (node.getOrThrow().tail, oldValue, newValue, -1)
                            }
                        } else {
                            let editedTail = editChain(node.getOrThrow().tail)
                            (Some(Node<K, V>(node.getOrThrow().hash, node.getOrThrow().key, node.getOrThrow().value, editedTail[0])), editedTail[1], editedTail[2], editedTail[3])
                        }
                    } else {
                        let newValue: ?V = { =>
                            let oldOption: ?V = None<V>
                            if (oldOption.isSome()) {
                                oldOption
                            } else {
                                Some(writeArgs[2])
                            }
                        }()
                        if (newValue.isSome()) {
                            (Some(Node<K, V>(writeHash, writeArgs[1], newValue.getOrThrow(), emptyChain<K, V>())), None<V>, newValue, 1)
                        } else {
                            (emptyChain<K, V>(), None<V>, None<V>, 0)
                        }
                    }
                }
                editChain({ =>
                    let beforeMigration = synchronized(writeBucket.f0) {
                        writeBucket.f1
                    }
                    if (beforeMigration[0]) {
                        beforeMigration[1]
                    } else {
                        let migratedChain = { =>
                            func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                if (sourceNode.isSome()) {
                                    let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                    if (((sourceNode.getOrThrow().hash & writeTable[1]) == writeIndex)) {
                                        Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                    } else {
                                        filteredTail
                                    }
                                } else {
                                    emptyChain<K, V>()
                                }
                            }
                            filterBucket((synchronized(writeTable[2][(writeIndex & writeTable[3])].f0) {
                                writeTable[2][(writeIndex & writeTable[3])].f1
                            })[1])
                        }()
                        synchronized(writeBucket.f0) {
                            writeBucket.f1 = (true, migratedChain)
                        }
                        migratedChain
                    }
                }())
            }()
            if ((editResult[1]).isSome()) {
                ()
            } else {
                if ((editResult[3] == 0)) {
                    synchronized(writeBucket.f0) {
                        writeBucket.f1 = (true, editResult[0])
                    }
                } else {
                    synchronized(writeArgs[0].f0) {
                        synchronized(writeBucket.f0) {
                            writeBucket.f1 = (true, editResult[0])
                        }
                        writeArgs[0].f2 = (writeArgs[0].f2 + editResult[3])
                    }
                }
            }
            editResult
        }
        if ((writeResult[3] == 1)) {
            if (synchronized(writeArgs[0].f0) {
                (((writeArgs[0].f1)[1] + 2) <= writeArgs[0].f2)
            }) {
                func lockStripes(stripeIndex: Int64): Unit {
                    if ((writeArgs[0].f4 <= stripeIndex)) {
                        let retiring = synchronized(writeArgs[0].f0) {
                            writeArgs[0].f1
                        }
                        if (synchronized(writeArgs[0].f0) {
                            ((retiring[1] + 2) <= writeArgs[0].f2)
                        }) {
                            let grownCapacity = ((retiring[1] + 1) * 2)
                            var migrationIndex = 0
                            while ((migrationIndex <= retiring[1])) {
                                let beforeMigration = synchronized(retiring[0][migrationIndex].f0) {
                                    retiring[0][migrationIndex].f1
                                }
                                if (beforeMigration[0]) {
                                    beforeMigration[1]
                                } else {
                                    let migratedChain = { =>
                                        func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                            if (sourceNode.isSome()) {
                                                let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                                if (((sourceNode.getOrThrow().hash & retiring[1]) == migrationIndex)) {
                                                    Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                                } else {
                                                    filteredTail
                                                }
                                            } else {
                                                emptyChain<K, V>()
                                            }
                                        }
                                        filterBucket((synchronized(retiring[2][(migrationIndex & retiring[3])].f0) {
                                            retiring[2][(migrationIndex & retiring[3])].f1
                                        })[1])
                                    }()
                                    synchronized(retiring[0][migrationIndex].f0) {
                                        retiring[0][migrationIndex].f1 = (true, migratedChain)
                                    }
                                    migratedChain
                                }
                                migrationIndex = (migrationIndex + 1)
                            }
                            let grownBuckets = Array<Bucket<K, V>>(grownCapacity, { _ => Bucket<K, V>(Mutex(), (false, emptyChain<K, V>())) })
                            synchronized(writeArgs[0].f0) {
                                writeArgs[0].f1 = (grownBuckets, (grownCapacity - 1), retiring[0], retiring[1])
                            }
                        } else {
                            ()
                        }
                    } else {
                        synchronized(writeArgs[0].f3[stripeIndex]) {
                            lockStripes((stripeIndex + 1))
                        }
                    }
                }
                lockStripes(0)
            } else {
                ()
            }
        } else {
            ()
        }
        writeResult[1]
    }

    func replace(key: K, value: V): ?V {
        let writeArgs = (this, key, value)
        let writeHash = writeArgs[0].f5(writeArgs[1])
        let writeResult = synchronized(writeArgs[0].f3[(writeHash & (writeArgs[0].f4 - 1))]) {
            let writeTable = synchronized(writeArgs[0].f0) {
                writeArgs[0].f1
            }
            let writeIndex = (writeHash & writeTable[1])
            let writeBucket = writeTable[0][writeIndex]
            let editResult = { =>
                func editChain(node: ?Node<K, V>): (?Node<K, V>, ?V, ?V, Int64) {
                    if (node.isSome()) {
                        if (if ((node.getOrThrow().hash == writeHash)) {
                            writeArgs[0].f6((writeArgs[1], node.getOrThrow().key))
                        } else {
                            false
                        }) {
                            let oldValue: ?V = Some(node.getOrThrow().value)
                            let newValue: ?V = { =>
                                let oldOption: ?V = oldValue
                                if (oldOption.isSome()) {
                                    Some(writeArgs[2])
                                } else {
                                    None<V>
                                }
                            }()
                            if (newValue.isSome()) {
                                (Some(Node<K, V>(writeHash, writeArgs[1], newValue.getOrThrow(), node.getOrThrow().tail)), oldValue, newValue, 0)
                            } else {
                                (node.getOrThrow().tail, oldValue, newValue, -1)
                            }
                        } else {
                            let editedTail = editChain(node.getOrThrow().tail)
                            (Some(Node<K, V>(node.getOrThrow().hash, node.getOrThrow().key, node.getOrThrow().value, editedTail[0])), editedTail[1], editedTail[2], editedTail[3])
                        }
                    } else {
                        let newValue: ?V = { =>
                            let oldOption: ?V = None<V>
                            if (oldOption.isSome()) {
                                Some(writeArgs[2])
                            } else {
                                None<V>
                            }
                        }()
                        if (newValue.isSome()) {
                            (Some(Node<K, V>(writeHash, writeArgs[1], newValue.getOrThrow(), emptyChain<K, V>())), None<V>, newValue, 1)
                        } else {
                            (emptyChain<K, V>(), None<V>, None<V>, 0)
                        }
                    }
                }
                editChain({ =>
                    let beforeMigration = synchronized(writeBucket.f0) {
                        writeBucket.f1
                    }
                    if (beforeMigration[0]) {
                        beforeMigration[1]
                    } else {
                        let migratedChain = { =>
                            func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                if (sourceNode.isSome()) {
                                    let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                    if (((sourceNode.getOrThrow().hash & writeTable[1]) == writeIndex)) {
                                        Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                    } else {
                                        filteredTail
                                    }
                                } else {
                                    emptyChain<K, V>()
                                }
                            }
                            filterBucket((synchronized(writeTable[2][(writeIndex & writeTable[3])].f0) {
                                writeTable[2][(writeIndex & writeTable[3])].f1
                            })[1])
                        }()
                        synchronized(writeBucket.f0) {
                            writeBucket.f1 = (true, migratedChain)
                        }
                        migratedChain
                    }
                }())
            }()
            if ((editResult[1]).isSome()) {
                if ((editResult[3] == 0)) {
                    synchronized(writeBucket.f0) {
                        writeBucket.f1 = (true, editResult[0])
                    }
                } else {
                    synchronized(writeArgs[0].f0) {
                        synchronized(writeBucket.f0) {
                            writeBucket.f1 = (true, editResult[0])
                        }
                        writeArgs[0].f2 = (writeArgs[0].f2 + editResult[3])
                    }
                }
            } else {
                ()
            }
            editResult
        }
        if ((writeResult[3] == 1)) {
            if (synchronized(writeArgs[0].f0) {
                (((writeArgs[0].f1)[1] + 2) <= writeArgs[0].f2)
            }) {
                func lockStripes(stripeIndex: Int64): Unit {
                    if ((writeArgs[0].f4 <= stripeIndex)) {
                        let retiring = synchronized(writeArgs[0].f0) {
                            writeArgs[0].f1
                        }
                        if (synchronized(writeArgs[0].f0) {
                            ((retiring[1] + 2) <= writeArgs[0].f2)
                        }) {
                            let grownCapacity = ((retiring[1] + 1) * 2)
                            var migrationIndex = 0
                            while ((migrationIndex <= retiring[1])) {
                                let beforeMigration = synchronized(retiring[0][migrationIndex].f0) {
                                    retiring[0][migrationIndex].f1
                                }
                                if (beforeMigration[0]) {
                                    beforeMigration[1]
                                } else {
                                    let migratedChain = { =>
                                        func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                            if (sourceNode.isSome()) {
                                                let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                                if (((sourceNode.getOrThrow().hash & retiring[1]) == migrationIndex)) {
                                                    Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                                } else {
                                                    filteredTail
                                                }
                                            } else {
                                                emptyChain<K, V>()
                                            }
                                        }
                                        filterBucket((synchronized(retiring[2][(migrationIndex & retiring[3])].f0) {
                                            retiring[2][(migrationIndex & retiring[3])].f1
                                        })[1])
                                    }()
                                    synchronized(retiring[0][migrationIndex].f0) {
                                        retiring[0][migrationIndex].f1 = (true, migratedChain)
                                    }
                                    migratedChain
                                }
                                migrationIndex = (migrationIndex + 1)
                            }
                            let grownBuckets = Array<Bucket<K, V>>(grownCapacity, { _ => Bucket<K, V>(Mutex(), (false, emptyChain<K, V>())) })
                            synchronized(writeArgs[0].f0) {
                                writeArgs[0].f1 = (grownBuckets, (grownCapacity - 1), retiring[0], retiring[1])
                            }
                        } else {
                            ()
                        }
                    } else {
                        synchronized(writeArgs[0].f3[stripeIndex]) {
                            lockStripes((stripeIndex + 1))
                        }
                    }
                }
                lockStripes(0)
            } else {
                ()
            }
        } else {
            ()
        }
        writeResult[1]
    }

    func remove(key: K): ?V {
        let writeArgs = (this, key, ())
        let writeHash = writeArgs[0].f5(writeArgs[1])
        let writeResult = synchronized(writeArgs[0].f3[(writeHash & (writeArgs[0].f4 - 1))]) {
            let writeTable = synchronized(writeArgs[0].f0) {
                writeArgs[0].f1
            }
            let writeIndex = (writeHash & writeTable[1])
            let writeBucket = writeTable[0][writeIndex]
            let editResult = { =>
                func editChain(node: ?Node<K, V>): (?Node<K, V>, ?V, ?V, Int64) {
                    if (node.isSome()) {
                        if (if ((node.getOrThrow().hash == writeHash)) {
                            writeArgs[0].f6((writeArgs[1], node.getOrThrow().key))
                        } else {
                            false
                        }) {
                            let oldValue: ?V = Some(node.getOrThrow().value)
                            let newValue: ?V = { =>
                                let oldOption: ?V = oldValue
                                None<V>
                            }()
                            if (newValue.isSome()) {
                                (Some(Node<K, V>(writeHash, writeArgs[1], newValue.getOrThrow(), node.getOrThrow().tail)), oldValue, newValue, 0)
                            } else {
                                (node.getOrThrow().tail, oldValue, newValue, -1)
                            }
                        } else {
                            let editedTail = editChain(node.getOrThrow().tail)
                            (Some(Node<K, V>(node.getOrThrow().hash, node.getOrThrow().key, node.getOrThrow().value, editedTail[0])), editedTail[1], editedTail[2], editedTail[3])
                        }
                    } else {
                        let newValue: ?V = { =>
                            let oldOption: ?V = None<V>
                            None<V>
                        }()
                        if (newValue.isSome()) {
                            (Some(Node<K, V>(writeHash, writeArgs[1], newValue.getOrThrow(), emptyChain<K, V>())), None<V>, newValue, 1)
                        } else {
                            (emptyChain<K, V>(), None<V>, None<V>, 0)
                        }
                    }
                }
                editChain({ =>
                    let beforeMigration = synchronized(writeBucket.f0) {
                        writeBucket.f1
                    }
                    if (beforeMigration[0]) {
                        beforeMigration[1]
                    } else {
                        let migratedChain = { =>
                            func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                if (sourceNode.isSome()) {
                                    let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                    if (((sourceNode.getOrThrow().hash & writeTable[1]) == writeIndex)) {
                                        Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                    } else {
                                        filteredTail
                                    }
                                } else {
                                    emptyChain<K, V>()
                                }
                            }
                            filterBucket((synchronized(writeTable[2][(writeIndex & writeTable[3])].f0) {
                                writeTable[2][(writeIndex & writeTable[3])].f1
                            })[1])
                        }()
                        synchronized(writeBucket.f0) {
                            writeBucket.f1 = (true, migratedChain)
                        }
                        migratedChain
                    }
                }())
            }()
            if ((editResult[1]).isSome()) {
                if ((editResult[3] == 0)) {
                    synchronized(writeBucket.f0) {
                        writeBucket.f1 = (true, editResult[0])
                    }
                } else {
                    synchronized(writeArgs[0].f0) {
                        synchronized(writeBucket.f0) {
                            writeBucket.f1 = (true, editResult[0])
                        }
                        writeArgs[0].f2 = (writeArgs[0].f2 + editResult[3])
                    }
                }
            } else {
                ()
            }
            editResult
        }
        if ((writeResult[3] == 1)) {
            if (synchronized(writeArgs[0].f0) {
                (((writeArgs[0].f1)[1] + 2) <= writeArgs[0].f2)
            }) {
                func lockStripes(stripeIndex: Int64): Unit {
                    if ((writeArgs[0].f4 <= stripeIndex)) {
                        let retiring = synchronized(writeArgs[0].f0) {
                            writeArgs[0].f1
                        }
                        if (synchronized(writeArgs[0].f0) {
                            ((retiring[1] + 2) <= writeArgs[0].f2)
                        }) {
                            let grownCapacity = ((retiring[1] + 1) * 2)
                            var migrationIndex = 0
                            while ((migrationIndex <= retiring[1])) {
                                let beforeMigration = synchronized(retiring[0][migrationIndex].f0) {
                                    retiring[0][migrationIndex].f1
                                }
                                if (beforeMigration[0]) {
                                    beforeMigration[1]
                                } else {
                                    let migratedChain = { =>
                                        func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                            if (sourceNode.isSome()) {
                                                let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                                if (((sourceNode.getOrThrow().hash & retiring[1]) == migrationIndex)) {
                                                    Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                                } else {
                                                    filteredTail
                                                }
                                            } else {
                                                emptyChain<K, V>()
                                            }
                                        }
                                        filterBucket((synchronized(retiring[2][(migrationIndex & retiring[3])].f0) {
                                            retiring[2][(migrationIndex & retiring[3])].f1
                                        })[1])
                                    }()
                                    synchronized(retiring[0][migrationIndex].f0) {
                                        retiring[0][migrationIndex].f1 = (true, migratedChain)
                                    }
                                    migratedChain
                                }
                                migrationIndex = (migrationIndex + 1)
                            }
                            let grownBuckets = Array<Bucket<K, V>>(grownCapacity, { _ => Bucket<K, V>(Mutex(), (false, emptyChain<K, V>())) })
                            synchronized(writeArgs[0].f0) {
                                writeArgs[0].f1 = (grownBuckets, (grownCapacity - 1), retiring[0], retiring[1])
                            }
                        } else {
                            ()
                        }
                    } else {
                        synchronized(writeArgs[0].f3[stripeIndex]) {
                            lockStripes((stripeIndex + 1))
                        }
                    }
                }
                lockStripes(0)
            } else {
                ()
            }
        } else {
            ()
        }
        writeResult[1]
    }

    func entryView(key: K, callback: ((K, ?V)) -> ?V): ?V {
        let writeArgs = (this, key, callback)
        let writeHash = writeArgs[0].f5(writeArgs[1])
        let writeResult = synchronized(writeArgs[0].f3[(writeHash & (writeArgs[0].f4 - 1))]) {
            let writeTable = synchronized(writeArgs[0].f0) {
                writeArgs[0].f1
            }
            let writeIndex = (writeHash & writeTable[1])
            let writeBucket = writeTable[0][writeIndex]
            let editResult = { =>
                func editChain(node: ?Node<K, V>): (?Node<K, V>, ?V, ?V, Int64) {
                    if (node.isSome()) {
                        if (if ((node.getOrThrow().hash == writeHash)) {
                            writeArgs[0].f6((writeArgs[1], node.getOrThrow().key))
                        } else {
                            false
                        }) {
                            let oldValue: ?V = Some(node.getOrThrow().value)
                            let newValue: ?V = { =>
                                let oldOption: ?V = oldValue
                                writeArgs[2]((writeArgs[1], oldOption))
                            }()
                            if (newValue.isSome()) {
                                (Some(Node<K, V>(writeHash, writeArgs[1], newValue.getOrThrow(), node.getOrThrow().tail)), oldValue, newValue, 0)
                            } else {
                                (node.getOrThrow().tail, oldValue, newValue, -1)
                            }
                        } else {
                            let editedTail = editChain(node.getOrThrow().tail)
                            (Some(Node<K, V>(node.getOrThrow().hash, node.getOrThrow().key, node.getOrThrow().value, editedTail[0])), editedTail[1], editedTail[2], editedTail[3])
                        }
                    } else {
                        let newValue: ?V = { =>
                            let oldOption: ?V = None<V>
                            writeArgs[2]((writeArgs[1], oldOption))
                        }()
                        if (newValue.isSome()) {
                            (Some(Node<K, V>(writeHash, writeArgs[1], newValue.getOrThrow(), emptyChain<K, V>())), None<V>, newValue, 1)
                        } else {
                            (emptyChain<K, V>(), None<V>, None<V>, 0)
                        }
                    }
                }
                editChain({ =>
                    let beforeMigration = synchronized(writeBucket.f0) {
                        writeBucket.f1
                    }
                    if (beforeMigration[0]) {
                        beforeMigration[1]
                    } else {
                        let migratedChain = { =>
                            func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                if (sourceNode.isSome()) {
                                    let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                    if (((sourceNode.getOrThrow().hash & writeTable[1]) == writeIndex)) {
                                        Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                    } else {
                                        filteredTail
                                    }
                                } else {
                                    emptyChain<K, V>()
                                }
                            }
                            filterBucket((synchronized(writeTable[2][(writeIndex & writeTable[3])].f0) {
                                writeTable[2][(writeIndex & writeTable[3])].f1
                            })[1])
                        }()
                        synchronized(writeBucket.f0) {
                            writeBucket.f1 = (true, migratedChain)
                        }
                        migratedChain
                    }
                }())
            }()
            if ((editResult[3] == 0)) {
                synchronized(writeBucket.f0) {
                    writeBucket.f1 = (true, editResult[0])
                }
            } else {
                synchronized(writeArgs[0].f0) {
                    synchronized(writeBucket.f0) {
                        writeBucket.f1 = (true, editResult[0])
                    }
                    writeArgs[0].f2 = (writeArgs[0].f2 + editResult[3])
                }
            }
            editResult
        }
        if ((writeResult[3] == 1)) {
            if (synchronized(writeArgs[0].f0) {
                (((writeArgs[0].f1)[1] + 2) <= writeArgs[0].f2)
            }) {
                func lockStripes(stripeIndex: Int64): Unit {
                    if ((writeArgs[0].f4 <= stripeIndex)) {
                        let retiring = synchronized(writeArgs[0].f0) {
                            writeArgs[0].f1
                        }
                        if (synchronized(writeArgs[0].f0) {
                            ((retiring[1] + 2) <= writeArgs[0].f2)
                        }) {
                            let grownCapacity = ((retiring[1] + 1) * 2)
                            var migrationIndex = 0
                            while ((migrationIndex <= retiring[1])) {
                                let beforeMigration = synchronized(retiring[0][migrationIndex].f0) {
                                    retiring[0][migrationIndex].f1
                                }
                                if (beforeMigration[0]) {
                                    beforeMigration[1]
                                } else {
                                    let migratedChain = { =>
                                        func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                            if (sourceNode.isSome()) {
                                                let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                                if (((sourceNode.getOrThrow().hash & retiring[1]) == migrationIndex)) {
                                                    Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                                } else {
                                                    filteredTail
                                                }
                                            } else {
                                                emptyChain<K, V>()
                                            }
                                        }
                                        filterBucket((synchronized(retiring[2][(migrationIndex & retiring[3])].f0) {
                                            retiring[2][(migrationIndex & retiring[3])].f1
                                        })[1])
                                    }()
                                    synchronized(retiring[0][migrationIndex].f0) {
                                        retiring[0][migrationIndex].f1 = (true, migratedChain)
                                    }
                                    migratedChain
                                }
                                migrationIndex = (migrationIndex + 1)
                            }
                            let grownBuckets = Array<Bucket<K, V>>(grownCapacity, { _ => Bucket<K, V>(Mutex(), (false, emptyChain<K, V>())) })
                            synchronized(writeArgs[0].f0) {
                                writeArgs[0].f1 = (grownBuckets, (grownCapacity - 1), retiring[0], retiring[1])
                            }
                        } else {
                            ()
                        }
                    } else {
                        synchronized(writeArgs[0].f3[stripeIndex]) {
                            lockStripes((stripeIndex + 1))
                        }
                    }
                }
                lockStripes(0)
            } else {
                ()
            }
        } else {
            ()
        }
        writeResult[2]
    }

    func contains(key: K): Bool {
        ({ =>
            let getArgs = (this, key)
            let readHash = getArgs[0].f5(getArgs[1])
            let readTable = synchronized(getArgs[0].f0) {
                getArgs[0].f1
            }
            let readSnapshot = synchronized(readTable[0][(readHash & readTable[1])].f0) {
                readTable[0][(readHash & readTable[1])].f1
            }
            func findEntry(scan: ?Node<K, V>): ?V {
                if (scan.isSome()) {
                    if (if ((scan.getOrThrow().hash == readHash)) {
                        getArgs[0].f6((getArgs[1], scan.getOrThrow().key))
                    } else {
                        false
                    }) {
                        Some(scan.getOrThrow().value)
                    } else {
                        findEntry(scan.getOrThrow().tail)
                    }
                } else {
                    None<V>
                }
            }
            findEntry(if (readSnapshot[0]) {
                readSnapshot[1]
            } else {
                (synchronized(readTable[2][(readHash & readTable[3])].f0) {
                    readTable[2][(readHash & readTable[3])].f1
                })[1]
            })
        }()).isSome()
    }

    func isEmpty(): Bool {
        ({ =>
            let sizeMap = this
            synchronized(sizeMap.f0) {
                sizeMap.f2
            }
        }() == 0)
    }

    prop size: Int64 {
        get() {
            let sizeMap = this
            synchronized(sizeMap.f0) {
                sizeMap.f2
            }
        }
    }

    func iterator(): Cursor<K, V> {
        Cursor<K, V>(synchronized(this.f0) {
            this.f1
        }, 0, emptyChain<K, V>())
    }
}

class Cursor<K, V> {
    Cursor(let f0: Head<K, V>, var f1: Int64, var f2: ?Node<K, V>) {}

    func next(): ?(K, V) {
        let cursor = this
        let iteratorTable = cursor.f0
        func nextBucket(_: Unit): ?(K, V) {
            let cursorChain = cursor.f2
            if (cursorChain.isSome()) {
                cursor.f2 = cursorChain.getOrThrow().tail
                Some((cursorChain.getOrThrow().key, cursorChain.getOrThrow().value))
            } else {
                let cursorIndex = cursor.f1
                if ((cursorIndex <= iteratorTable[1])) {
                    cursor.f2 = { =>
                        let cursorSnapshot = synchronized(iteratorTable[0][cursorIndex].f0) {
                            iteratorTable[0][cursorIndex].f1
                        }
                        if (cursorSnapshot[0]) {
                            cursorSnapshot[1]
                        } else {
                            func filterBucket(sourceNode: ?Node<K, V>): ?Node<K, V> {
                                if (sourceNode.isSome()) {
                                    let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                    if (((sourceNode.getOrThrow().hash & iteratorTable[1]) == cursorIndex)) {
                                        Some(Node<K, V>(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                    } else {
                                        filteredTail
                                    }
                                } else {
                                    emptyChain<K, V>()
                                }
                            }
                            filterBucket((synchronized(iteratorTable[2][(cursorIndex & iteratorTable[3])].f0) {
                                iteratorTable[2][(cursorIndex & iteratorTable[3])].f1
                            })[1])
                        }
                    }()
                    cursor.f1 = (cursorIndex + 1)
                    nextBucket(())
                } else {
                    None<(K, V)>
                }
            }
        }
        nextBucket(())
    }
}

func makeTableWithKeyOps<K, V>(hash: (K) -> Int64, equal: ((K, K)) -> Bool): Table<K, V> {
    Table<K, V>(Mutex(), (Array<Bucket<K, V>>(16, { _ => Bucket<K, V>(Mutex(), (true, emptyChain<K, V>())) }), 15, Array<Bucket<K, V>>(), 0), 0, Array<Mutex>(16, { _ => Mutex() }), 16, hash, equal)
}

func makeTable<K, V>(): Table<K, V> where K <: Hashable & Equatable<K> {
    makeTableWithKeyOps<K, V>({ key: K => key.hashCode() }, { pair: (K, K) => pair[0] == pair[1] })
}
