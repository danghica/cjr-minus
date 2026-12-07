// A bounded pipe adapter for the SAME emitted CJR controller used on macOS.
// The web service supplies catalog/context data; it cannot reorder this queue.
import std.env.*
import std.convert.*
import std.random.*
import std.collection.*

class SaltHost {
    var context = Array<Int64>()
    var catalog = Array<Int64>()
    var command = "none"
    var argument: Int64 = 0
}
func saltOpen(): SaltHost { SaltHost() }
func saltNext(host: SaltHost): (Int64, Int64) {
    host.command = "none"; host.argument = 0
    let line = getStdIn().readln()
    if (line.isNone()) { return (99, 0) }
    let parts = line.getOrThrow().split("\t")
    if (parts.size != 4) { throw IllegalArgumentException("Invalid controller request") }
    let code = Int64.parse(parts[0]); let value = Int64.parse(parts[1])
    if (code < 0 || code > 99 || value < -1 || value > 1000000000000) {
        throw IllegalArgumentException("Controller event outside bounds")
    }
    host.context = if (parts[2].isEmpty()) { Array<Int64>() } else { parts[2].split(",").map { x => Int64.parse(x) } }
    host.catalog = if (parts[3].isEmpty()) { Array<Int64>() } else { parts[3].split(",").map { x => Int64.parse(x) } }
    if (host.context.size > 10000 || host.catalog.size > 10000) { throw IllegalArgumentException("Catalog limit") }
    return (code, value)
}
func saltPrepare(host: SaltHost, page: Int64): Unit {}
func saltContextSize(host: SaltHost): Int64 { host.context.size }
func saltContextAt(host: SaltHost, index: Int64): Int64 { host.context[index] }
func saltHasTrack(host: SaltHost, id: Int64): Bool { host.catalog.contains(id) }
func saltFinished(host: SaltHost): Int64 { -1 }
func saltRandom(bound: Int64): Int64 { (Random().nextInt64() & 0x7FFFFFFFFFFFFFFF) % max(1, bound) }
func saltPlay(host: SaltHost, id: Int64, generation: Int64): Bool {
    host.command = "play"; host.argument = id
    return false // Only a browser acknowledgement can establish Playing.
}
func saltResume(host: SaltHost): Bool { host.command = "resume"; return false }
func saltCommand(host: SaltHost, code: Int64, value: Int64): Unit {
    host.command = match (code) {
        case 0 => "stop"
        case 2 => "pause"
        case 5 => "seek"
        case 6 => "volume"
        case _ => "none"
    }
    host.argument = value
}
func saltRender(host: SaltHost, queue: ListNode, index: Int64, status: Int64, generation: Int64, repeatMode: Int64): Unit {
    let ids = ArrayList<String>()
    var node = queue
    while (node.nonempty) { ids.add(node.value.toString()); node = node.next }
    println(String.join(ids.toArray(), delimiter: ",") + "\t${index}\t${status}\t${generation}\t${repeatMode}\t${host.command}\t${host.argument}")
    getStdOut().flush()
}
func saltClose(host: SaltHost): Unit {}
