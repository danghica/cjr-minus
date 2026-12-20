// Generated from Cjr.Concurrent.Examples.ConcurrentHashMap by ExtractMap.lean
import std.sync.Mutex

type Choice = (Bool, Int64)
type KeyPair = (Int64, Int64)
type Head = (Array<Bucket>, Int64, Array<Bucket>, Int64)
type View = (Int64, Choice)

class Node {
    Node(let hash: Int64, let key: Int64, let value: Int64, let tail: ?Node) {}
}

func emptyChain(): ?Node { None }

class Bucket {
    Bucket(let f0: Mutex, var f1: (Bool, ?Node)) {}
}

func asOption<T>(pair: (Bool, T)): ?T {
    if (pair[0]) { Some(pair[1]) } else { None }
}

class Table {
    Table(let f0: Mutex, var f1: Head, var f2: Int64, let f3: Array<Mutex>,
        let f4: Int64, let f5: (Int64) -> Int64, let f6: (KeyPair) -> Bool) {}

    func get(key: Int64): ?Int64 {
        asOption({ =>
            let getArgs = (this, key)
            let readHash = getArgs[0].f5(getArgs[1])
            let readTable = synchronized(getArgs[0].f0) {
                getArgs[0].f1
            }
            let readSnapshot = synchronized(readTable[0][(readHash & readTable[1])].f0) {
                readTable[0][(readHash & readTable[1])].f1
            }
            func findEntry(scan: ?Node): Choice {
                if (scan.isSome()) {
                    if (if ((scan.getOrThrow().hash == readHash)) {
                        getArgs[0].f6((getArgs[1], scan.getOrThrow().key))
                    } else {
                        false
                    }) {
                        (true, scan.getOrThrow().value)
                    } else {
                        findEntry(scan.getOrThrow().tail)
                    }
                } else {
                    (false, 0)
                }
            }
            findEntry(if (readSnapshot[0]) {
                readSnapshot[1]
            } else {
                (synchronized(readTable[2][(readHash & readTable[3])].f0) {
                    readTable[2][(readHash & readTable[3])].f1
                })[1]
            })
        }())
    }

    func add(key: Int64, value: Int64): ?Int64 {
        asOption({ =>
            let writeArgs = (this, key, value)
            let writeHash = writeArgs[0].f5(writeArgs[1])
            let writeResult = synchronized(writeArgs[0].f3[(writeHash & (writeArgs[0].f4 - 1))]) {
                let writeTable = synchronized(writeArgs[0].f0) {
                    writeArgs[0].f1
                }
                let writeIndex = (writeHash & writeTable[1])
                let writeBucket = writeTable[0][writeIndex]
                let editResult = { =>
                    func editChain(node: ?Node): (?Node, Choice, Choice, Int64) {
                        if (node.isSome()) {
                            if (if ((node.getOrThrow().hash == writeHash)) {
                                writeArgs[0].f6((writeArgs[1], node.getOrThrow().key))
                            } else {
                                false
                            }) {
                                let oldValue = (true, node.getOrThrow().value)
                                let newValue = { =>
                                    let oldOption = oldValue
                                    (true, writeArgs[2])
                                }()
                                if (newValue[0]) {
                                    (Some(Node(writeHash, writeArgs[1], newValue[1], node.getOrThrow().tail)), oldValue, newValue, 0)
                                } else {
                                    (node.getOrThrow().tail, oldValue, newValue, -1)
                                }
                            } else {
                                let editedTail = editChain(node.getOrThrow().tail)
                                (Some(Node(node.getOrThrow().hash, node.getOrThrow().key, node.getOrThrow().value, editedTail[0])), editedTail[1], editedTail[2], editedTail[3])
                            }
                        } else {
                            let newValue = { =>
                                let oldOption = (false, 0)
                                (true, writeArgs[2])
                            }()
                            if (newValue[0]) {
                                (Some(Node(writeHash, writeArgs[1], newValue[1], emptyChain())), (false, 0), newValue, 1)
                            } else {
                                (emptyChain(), (false, 0), (false, 0), 0)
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
                                func filterBucket(sourceNode: ?Node): ?Node {
                                    if (sourceNode.isSome()) {
                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                        if (((sourceNode.getOrThrow().hash & writeTable[1]) == writeIndex)) {
                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                        } else {
                                            filteredTail
                                        }
                                    } else {
                                        emptyChain()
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
                                func finishMigration(migrationIndex: Int64): Unit {
                                    if ((migrationIndex <= retiring[1])) {
                                        let beforeMigration = synchronized(retiring[0][migrationIndex].f0) {
                                            retiring[0][migrationIndex].f1
                                        }
                                        if (beforeMigration[0]) {
                                            beforeMigration[1]
                                        } else {
                                            let migratedChain = { =>
                                                func filterBucket(sourceNode: ?Node): ?Node {
                                                    if (sourceNode.isSome()) {
                                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                                        if (((sourceNode.getOrThrow().hash & retiring[1]) == migrationIndex)) {
                                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                                        } else {
                                                            filteredTail
                                                        }
                                                    } else {
                                                        emptyChain()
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
                                        finishMigration((migrationIndex + 1))
                                    } else {
                                        ()
                                    }
                                }
                                finishMigration(0)
                                let grownBuckets = Array<Bucket>(grownCapacity, { _ => Bucket(Mutex(), (false, emptyChain())) })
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
        }())
    }

    func addIfAbsent(key: Int64, value: Int64): ?Int64 {
        asOption({ =>
            let writeArgs = (this, key, value)
            let writeHash = writeArgs[0].f5(writeArgs[1])
            let writeResult = synchronized(writeArgs[0].f3[(writeHash & (writeArgs[0].f4 - 1))]) {
                let writeTable = synchronized(writeArgs[0].f0) {
                    writeArgs[0].f1
                }
                let writeIndex = (writeHash & writeTable[1])
                let writeBucket = writeTable[0][writeIndex]
                let editResult = { =>
                    func editChain(node: ?Node): (?Node, Choice, Choice, Int64) {
                        if (node.isSome()) {
                            if (if ((node.getOrThrow().hash == writeHash)) {
                                writeArgs[0].f6((writeArgs[1], node.getOrThrow().key))
                            } else {
                                false
                            }) {
                                let oldValue = (true, node.getOrThrow().value)
                                let newValue = { =>
                                    let oldOption = oldValue
                                    if (oldOption[0]) {
                                        oldOption
                                    } else {
                                        (true, writeArgs[2])
                                    }
                                }()
                                if (newValue[0]) {
                                    (Some(Node(writeHash, writeArgs[1], newValue[1], node.getOrThrow().tail)), oldValue, newValue, 0)
                                } else {
                                    (node.getOrThrow().tail, oldValue, newValue, -1)
                                }
                            } else {
                                let editedTail = editChain(node.getOrThrow().tail)
                                (Some(Node(node.getOrThrow().hash, node.getOrThrow().key, node.getOrThrow().value, editedTail[0])), editedTail[1], editedTail[2], editedTail[3])
                            }
                        } else {
                            let newValue = { =>
                                let oldOption = (false, 0)
                                if (oldOption[0]) {
                                    oldOption
                                } else {
                                    (true, writeArgs[2])
                                }
                            }()
                            if (newValue[0]) {
                                (Some(Node(writeHash, writeArgs[1], newValue[1], emptyChain())), (false, 0), newValue, 1)
                            } else {
                                (emptyChain(), (false, 0), (false, 0), 0)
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
                                func filterBucket(sourceNode: ?Node): ?Node {
                                    if (sourceNode.isSome()) {
                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                        if (((sourceNode.getOrThrow().hash & writeTable[1]) == writeIndex)) {
                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                        } else {
                                            filteredTail
                                        }
                                    } else {
                                        emptyChain()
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
                if ((editResult[1])[0]) {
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
                                func finishMigration(migrationIndex: Int64): Unit {
                                    if ((migrationIndex <= retiring[1])) {
                                        let beforeMigration = synchronized(retiring[0][migrationIndex].f0) {
                                            retiring[0][migrationIndex].f1
                                        }
                                        if (beforeMigration[0]) {
                                            beforeMigration[1]
                                        } else {
                                            let migratedChain = { =>
                                                func filterBucket(sourceNode: ?Node): ?Node {
                                                    if (sourceNode.isSome()) {
                                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                                        if (((sourceNode.getOrThrow().hash & retiring[1]) == migrationIndex)) {
                                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                                        } else {
                                                            filteredTail
                                                        }
                                                    } else {
                                                        emptyChain()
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
                                        finishMigration((migrationIndex + 1))
                                    } else {
                                        ()
                                    }
                                }
                                finishMigration(0)
                                let grownBuckets = Array<Bucket>(grownCapacity, { _ => Bucket(Mutex(), (false, emptyChain())) })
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
        }())
    }

    func replace(key: Int64, value: Int64): ?Int64 {
        asOption({ =>
            let writeArgs = (this, key, value)
            let writeHash = writeArgs[0].f5(writeArgs[1])
            let writeResult = synchronized(writeArgs[0].f3[(writeHash & (writeArgs[0].f4 - 1))]) {
                let writeTable = synchronized(writeArgs[0].f0) {
                    writeArgs[0].f1
                }
                let writeIndex = (writeHash & writeTable[1])
                let writeBucket = writeTable[0][writeIndex]
                let editResult = { =>
                    func editChain(node: ?Node): (?Node, Choice, Choice, Int64) {
                        if (node.isSome()) {
                            if (if ((node.getOrThrow().hash == writeHash)) {
                                writeArgs[0].f6((writeArgs[1], node.getOrThrow().key))
                            } else {
                                false
                            }) {
                                let oldValue = (true, node.getOrThrow().value)
                                let newValue = { =>
                                    let oldOption = oldValue
                                    if (oldOption[0]) {
                                        (true, writeArgs[2])
                                    } else {
                                        (false, 0)
                                    }
                                }()
                                if (newValue[0]) {
                                    (Some(Node(writeHash, writeArgs[1], newValue[1], node.getOrThrow().tail)), oldValue, newValue, 0)
                                } else {
                                    (node.getOrThrow().tail, oldValue, newValue, -1)
                                }
                            } else {
                                let editedTail = editChain(node.getOrThrow().tail)
                                (Some(Node(node.getOrThrow().hash, node.getOrThrow().key, node.getOrThrow().value, editedTail[0])), editedTail[1], editedTail[2], editedTail[3])
                            }
                        } else {
                            let newValue = { =>
                                let oldOption = (false, 0)
                                if (oldOption[0]) {
                                    (true, writeArgs[2])
                                } else {
                                    (false, 0)
                                }
                            }()
                            if (newValue[0]) {
                                (Some(Node(writeHash, writeArgs[1], newValue[1], emptyChain())), (false, 0), newValue, 1)
                            } else {
                                (emptyChain(), (false, 0), (false, 0), 0)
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
                                func filterBucket(sourceNode: ?Node): ?Node {
                                    if (sourceNode.isSome()) {
                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                        if (((sourceNode.getOrThrow().hash & writeTable[1]) == writeIndex)) {
                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                        } else {
                                            filteredTail
                                        }
                                    } else {
                                        emptyChain()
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
                if ((editResult[1])[0]) {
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
                                func finishMigration(migrationIndex: Int64): Unit {
                                    if ((migrationIndex <= retiring[1])) {
                                        let beforeMigration = synchronized(retiring[0][migrationIndex].f0) {
                                            retiring[0][migrationIndex].f1
                                        }
                                        if (beforeMigration[0]) {
                                            beforeMigration[1]
                                        } else {
                                            let migratedChain = { =>
                                                func filterBucket(sourceNode: ?Node): ?Node {
                                                    if (sourceNode.isSome()) {
                                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                                        if (((sourceNode.getOrThrow().hash & retiring[1]) == migrationIndex)) {
                                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                                        } else {
                                                            filteredTail
                                                        }
                                                    } else {
                                                        emptyChain()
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
                                        finishMigration((migrationIndex + 1))
                                    } else {
                                        ()
                                    }
                                }
                                finishMigration(0)
                                let grownBuckets = Array<Bucket>(grownCapacity, { _ => Bucket(Mutex(), (false, emptyChain())) })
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
        }())
    }

    func remove(key: Int64): ?Int64 {
        asOption({ =>
            let writeArgs = (this, key, ())
            let writeHash = writeArgs[0].f5(writeArgs[1])
            let writeResult = synchronized(writeArgs[0].f3[(writeHash & (writeArgs[0].f4 - 1))]) {
                let writeTable = synchronized(writeArgs[0].f0) {
                    writeArgs[0].f1
                }
                let writeIndex = (writeHash & writeTable[1])
                let writeBucket = writeTable[0][writeIndex]
                let editResult = { =>
                    func editChain(node: ?Node): (?Node, Choice, Choice, Int64) {
                        if (node.isSome()) {
                            if (if ((node.getOrThrow().hash == writeHash)) {
                                writeArgs[0].f6((writeArgs[1], node.getOrThrow().key))
                            } else {
                                false
                            }) {
                                let oldValue = (true, node.getOrThrow().value)
                                let newValue = { =>
                                    let oldOption = oldValue
                                    (false, 0)
                                }()
                                if (newValue[0]) {
                                    (Some(Node(writeHash, writeArgs[1], newValue[1], node.getOrThrow().tail)), oldValue, newValue, 0)
                                } else {
                                    (node.getOrThrow().tail, oldValue, newValue, -1)
                                }
                            } else {
                                let editedTail = editChain(node.getOrThrow().tail)
                                (Some(Node(node.getOrThrow().hash, node.getOrThrow().key, node.getOrThrow().value, editedTail[0])), editedTail[1], editedTail[2], editedTail[3])
                            }
                        } else {
                            let newValue = { =>
                                let oldOption = (false, 0)
                                (false, 0)
                            }()
                            if (newValue[0]) {
                                (Some(Node(writeHash, writeArgs[1], newValue[1], emptyChain())), (false, 0), newValue, 1)
                            } else {
                                (emptyChain(), (false, 0), (false, 0), 0)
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
                                func filterBucket(sourceNode: ?Node): ?Node {
                                    if (sourceNode.isSome()) {
                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                        if (((sourceNode.getOrThrow().hash & writeTable[1]) == writeIndex)) {
                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                        } else {
                                            filteredTail
                                        }
                                    } else {
                                        emptyChain()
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
                if ((editResult[1])[0]) {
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
                                func finishMigration(migrationIndex: Int64): Unit {
                                    if ((migrationIndex <= retiring[1])) {
                                        let beforeMigration = synchronized(retiring[0][migrationIndex].f0) {
                                            retiring[0][migrationIndex].f1
                                        }
                                        if (beforeMigration[0]) {
                                            beforeMigration[1]
                                        } else {
                                            let migratedChain = { =>
                                                func filterBucket(sourceNode: ?Node): ?Node {
                                                    if (sourceNode.isSome()) {
                                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                                        if (((sourceNode.getOrThrow().hash & retiring[1]) == migrationIndex)) {
                                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                                        } else {
                                                            filteredTail
                                                        }
                                                    } else {
                                                        emptyChain()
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
                                        finishMigration((migrationIndex + 1))
                                    } else {
                                        ()
                                    }
                                }
                                finishMigration(0)
                                let grownBuckets = Array<Bucket>(grownCapacity, { _ => Bucket(Mutex(), (false, emptyChain())) })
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
        }())
    }

    func entryView(key: Int64, callback: (View) -> Choice): ?Int64 {
        asOption({ =>
            let writeArgs = (this, key, callback)
            let writeHash = writeArgs[0].f5(writeArgs[1])
            let writeResult = synchronized(writeArgs[0].f3[(writeHash & (writeArgs[0].f4 - 1))]) {
                let writeTable = synchronized(writeArgs[0].f0) {
                    writeArgs[0].f1
                }
                let writeIndex = (writeHash & writeTable[1])
                let writeBucket = writeTable[0][writeIndex]
                let editResult = { =>
                    func editChain(node: ?Node): (?Node, Choice, Choice, Int64) {
                        if (node.isSome()) {
                            if (if ((node.getOrThrow().hash == writeHash)) {
                                writeArgs[0].f6((writeArgs[1], node.getOrThrow().key))
                            } else {
                                false
                            }) {
                                let oldValue = (true, node.getOrThrow().value)
                                let newValue = { =>
                                    let oldOption = oldValue
                                    writeArgs[2]((writeArgs[1], oldOption))
                                }()
                                if (newValue[0]) {
                                    (Some(Node(writeHash, writeArgs[1], newValue[1], node.getOrThrow().tail)), oldValue, newValue, 0)
                                } else {
                                    (node.getOrThrow().tail, oldValue, newValue, -1)
                                }
                            } else {
                                let editedTail = editChain(node.getOrThrow().tail)
                                (Some(Node(node.getOrThrow().hash, node.getOrThrow().key, node.getOrThrow().value, editedTail[0])), editedTail[1], editedTail[2], editedTail[3])
                            }
                        } else {
                            let newValue = { =>
                                let oldOption = (false, 0)
                                writeArgs[2]((writeArgs[1], oldOption))
                            }()
                            if (newValue[0]) {
                                (Some(Node(writeHash, writeArgs[1], newValue[1], emptyChain())), (false, 0), newValue, 1)
                            } else {
                                (emptyChain(), (false, 0), (false, 0), 0)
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
                                func filterBucket(sourceNode: ?Node): ?Node {
                                    if (sourceNode.isSome()) {
                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                        if (((sourceNode.getOrThrow().hash & writeTable[1]) == writeIndex)) {
                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                        } else {
                                            filteredTail
                                        }
                                    } else {
                                        emptyChain()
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
                                func finishMigration(migrationIndex: Int64): Unit {
                                    if ((migrationIndex <= retiring[1])) {
                                        let beforeMigration = synchronized(retiring[0][migrationIndex].f0) {
                                            retiring[0][migrationIndex].f1
                                        }
                                        if (beforeMigration[0]) {
                                            beforeMigration[1]
                                        } else {
                                            let migratedChain = { =>
                                                func filterBucket(sourceNode: ?Node): ?Node {
                                                    if (sourceNode.isSome()) {
                                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                                        if (((sourceNode.getOrThrow().hash & retiring[1]) == migrationIndex)) {
                                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                                        } else {
                                                            filteredTail
                                                        }
                                                    } else {
                                                        emptyChain()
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
                                        finishMigration((migrationIndex + 1))
                                    } else {
                                        ()
                                    }
                                }
                                finishMigration(0)
                                let grownBuckets = Array<Bucket>(grownCapacity, { _ => Bucket(Mutex(), (false, emptyChain())) })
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
        }())
    }

    func contains(key: Int64): Bool {
        ({ =>
            let getArgs = (this, key)
            let readHash = getArgs[0].f5(getArgs[1])
            let readTable = synchronized(getArgs[0].f0) {
                getArgs[0].f1
            }
            let readSnapshot = synchronized(readTable[0][(readHash & readTable[1])].f0) {
                readTable[0][(readHash & readTable[1])].f1
            }
            func findEntry(scan: ?Node): Choice {
                if (scan.isSome()) {
                    if (if ((scan.getOrThrow().hash == readHash)) {
                        getArgs[0].f6((getArgs[1], scan.getOrThrow().key))
                    } else {
                        false
                    }) {
                        (true, scan.getOrThrow().value)
                    } else {
                        findEntry(scan.getOrThrow().tail)
                    }
                } else {
                    (false, 0)
                }
            }
            findEntry(if (readSnapshot[0]) {
                readSnapshot[1]
            } else {
                (synchronized(readTable[2][(readHash & readTable[3])].f0) {
                    readTable[2][(readHash & readTable[3])].f1
                })[1]
            })
        }())[0]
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

    func iterator(): Cursor {
        Cursor(synchronized(this.f0) {
            this.f1
        }, 0, emptyChain())
    }
}

class Cursor {
    Cursor(let f0: Head, var f1: Int64, var f2: ?Node) {}

    func next(): ?KeyPair {
        asOption({ =>
            let cursor = this
            let iteratorTable = cursor.f0
            func nextBucket(_: Unit): (Bool, KeyPair) {
                let cursorChain = cursor.f2
                if (cursorChain.isSome()) {
                    cursor.f2 = cursorChain.getOrThrow().tail
                    (true, (cursorChain.getOrThrow().key, cursorChain.getOrThrow().value))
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
                                func filterBucket(sourceNode: ?Node): ?Node {
                                    if (sourceNode.isSome()) {
                                        let filteredTail = filterBucket(sourceNode.getOrThrow().tail)
                                        if (((sourceNode.getOrThrow().hash & iteratorTable[1]) == cursorIndex)) {
                                            Some(Node(sourceNode.getOrThrow().hash, sourceNode.getOrThrow().key, sourceNode.getOrThrow().value, filteredTail))
                                        } else {
                                            filteredTail
                                        }
                                    } else {
                                        emptyChain()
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
                        (false, (0, 0))
                    }
                }
            }
            nextBucket(())
        }())
    }
}

func makeTable(): Table {
    Table(Mutex(), (Array<Bucket>(2, { _ => Bucket(Mutex(), (true, emptyChain())) }), 1, Array<Bucket>(), 0), 0, Array<Mutex>(2, { _ => Mutex() }), 2, { key: Int64 => key }, { keyPair: KeyPair => (keyPair[0] == keyPair[1]) })
}
