import std.process.*
import std.io.*
import std.env.*
import std.convert.*
import std.random.*
import std.collection.*

class SaltHost {
    let app: BrowserApp
    let helper: SubProcess
    let input: BufferedInputStream<InputStream>
    var event = AppEvent(0, 0, "{}")
    var context = Array<Int64>()
    var catalog = Array<Int64>()
    var finished: Int64 = -1
    var snapshot = "{}"
    var ok = true
    let random = Random()

    init() {
        let assets = getVariable("SALTPLAYER_ASSETS").getOrThrow()
        let executable = getVariable("SALTPLAYER_HELPER").getOrThrow()
        let storage = getVariable("SALTPLAYER_HOME") ?? (getHomeDirectory().toString() + "/Music/SaltPlayer")
        app = BrowserApp(assets, imageRoot: storage + "/Artwork")
        helper = launch(executable, [], stdIn: Pipe, stdOut: Pipe)
        input = BufferedInputStream(helper.stdOutPipe)
        spawn { => app.serve() }
        println("SaltPlayer: http://${app.authority}/")
        getStdOut().flush()
    }
    func rpc(command: String): Bool {
        try {
            helper.stdInPipe.write((command + "\n").toArray())
            let bytes = ArrayList<Byte>()
            while (true) {
                let byte = input.readByte().getOrThrow()
                if (byte == 10) { break }
                if (bytes.size > 64 * 1024 * 1024) { throw IllegalArgumentException("Service response too large") }
                bytes.add(byte)
            }
            let response = String.fromUtf8(bytes.toArray()).split("\t", 3)
            if (response.size != 3) { throw IllegalArgumentException("Invalid service response") }
            ok = response[0] != "!"
            if (ok) {
                let lists = response[0].split("|", 2)
                context = if (lists[0].isEmpty()) { Array<Int64>() } else { lists[0].split(",").map { value => Int64.parse(value) } }
                catalog = if (lists.size < 2 || lists[1].isEmpty()) { Array<Int64>() } else { lists[1].split(",").map { value => Int64.parse(value) } }
            }
            finished = Int64.parse(response[1]); snapshot = response[2]
            return ok
        } catch (error: Exception) {
            getStdErr().write(("SaltPlayer service: " + error.toString() + "\n").toArray())
            getStdErr().flush()
            snapshot = "{\"error\":\"The macOS audio service stopped. Restart SaltPlayer.\"}"
            ok = false
            return false
        }
    }
}

func saltOpen(): SaltHost { SaltHost() }
func saltNext(host: SaltHost): (Int64, Int64) {
    host.event = host.app.next()
    return (host.event.code, host.event.value)
}
func saltPrepare(host: SaltHost, page: Int64): Unit {
    // Raw tabs/newlines are not valid inside JSON strings. Reject them before
    // passing data to the line-framed local service protocol.
    let body = host.event.body
    if (body.contains("\n") || body.contains("\r") || body.contains("\t")) {
        host.rpc("view\t${page}\t{}")
    } else { host.rpc("view\t${page}\t${body}") }
}
func saltContextSize(host: SaltHost): Int64 { min(host.context.size, 10000) }
func saltContextAt(host: SaltHost, index: Int64): Int64 { host.context[index] }
func saltHasTrack(host: SaltHost, id: Int64): Bool { host.catalog.contains(id) }
func saltFinished(host: SaltHost): Int64 { host.finished }
func saltRandom(bound: Int64): Int64 { (Random().nextInt64() & 0x7FFFFFFFFFFFFFFF) % max(1, bound) }
func saltResume(host: SaltHost): Bool { host.rpc("resume") }
func saltPlay(host: SaltHost, id: Int64, generation: Int64): Bool { host.rpc("play\t${id}\t${generation}") }
func saltCommand(host: SaltHost, code: Int64, value: Int64): Unit {
    let command = match (code) {
        case 0 => "stop"
        case 2 => "pause"
        case 5 => "seek\t${max(0, value)}"
        case 6 => "volume\t${max(0, min(100, value))}"
        case _ => "view\t0\t{}"
    }
    host.rpc(command)
}
func saltRender(host: SaltHost, queue: ListNode, index: Int64, status: Int64, generation: Int64, repeatMode: Int64): Unit {
    let ids = ArrayList<String>()
    var node = queue
    while (node.nonempty) { ids.add(node.value.toString()); node = node.next }
    host.rpc("publish\t${status}\t${index}\t${generation}\t" + String.join(ids.toArray(), delimiter: ","))
    let json = host.snapshot
    host.app.complete(host.event, "{\"repeatMode\":${repeatMode},\"state\":" + json + "}")
}
func saltClose(host: SaltHost): Unit {
    host.app.close()
    host.helper.stdInPipe.write("quit\n".toArray())
    host.helper.wait(timeout: 3 * Duration.second)
}
