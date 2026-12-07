// An application transport for richer clients. The existing form-only controls
// keep their original CSP and 64-byte body limit. Mutations are serialized by
// the application's CJR event worker; HTTP threads never change player state.
import std.collection.*
import std.net.*
import std.sync.*
import std.convert.*
import std.fs.*

class AppEvent {
    let code: Int64
    let value: Int64
    let body: String
    var response = "{}"
    var ready = false
    init(code: Int64, value: Int64, body: String) {
        this.code = code
        this.value = value
        this.body = body
    }
}

class BrowserApp {
    let listener = TcpServerSocket(bindAt: IPSocketAddress("127.0.0.1", 0))
    let mutex = Mutex()
    let changed = synchronized(mutex) { mutex.condition() }
    let events = ArrayList<AppEvent>()
    let assetRoot: String
    let imageRoot: String
    var closed = false
    init(assetRoot: String, imageRoot!: String = "") {
        this.assetRoot = assetRoot; this.imageRoot = imageRoot; listener.bind()
    }
    prop authority: String { get() { listener.localAddress.toString() } }

    func next(): AppEvent {
        synchronized(mutex) {
            while (events.isEmpty() && !closed) { changed.wait() }
            if (events.isEmpty()) { return AppEvent(99, 0, "{}") }
            return events.remove(at: 0)
        }
    }
    func complete(event: AppEvent, response: String): Unit {
        synchronized(mutex) { event.response = response; event.ready = true; changed.notifyAll() }
    }
    func submit(event: AppEvent): String {
        synchronized(mutex) {
            if (closed || events.size >= 64) { return "{\"error\":\"Application busy or closed\"}" }
            events.add(event)
            changed.notifyAll()
            // Bound abandoned HTTP requests, including helper failure.
            let delivered = changed.waitUntil({ => event.ready || closed }, timeout: 30 * Duration.second)
            if (!delivered || !event.ready) { return "{\"error\":\"Application did not respond\"}" }
            return event.response
        }
    }
    func close(): Unit {
        synchronized(mutex) { closed = true; changed.notifyAll() }
        listener.close()
    }
    func reply(socket: TcpSocket, status: String, mime: String, data: Array<Byte>): Unit {
        let header = "HTTP/1.1 ${status}\r\nConnection: close\r\nCache-Control: no-store\r\n" +
            "Content-Type: ${mime}\r\nX-Content-Type-Options: nosniff\r\n" +
            "Content-Security-Policy: default-src 'none'; script-src 'self'; style-src 'self'; " +
            "connect-src 'self'; img-src 'self' data:; frame-ancestors 'none'; base-uri 'none'; form-action 'self'\r\n" +
            "Content-Length: ${data.size}\r\n\r\n"
        socket.write(header.toArray()); socket.write(data)
    }
    func handle(socket: TcpSocket): Unit {
        socket.readTimeout = 5 * Duration.second
        socket.writeTimeout = 5 * Duration.second
        let request = readRequest(socket, maxBody: 8192)
        if (request.host != authority || (request.method == "POST" && request.origin != "http://${authority}")) {
            reply(socket, "403 Forbidden", "text/plain", "Invalid origin".toArray()); return
        }
        if (request.method == "GET" && ["/", "/app.js", "/style.css"].contains(request.path)) {
            let name = if (request.path == "/") { "/index.html" } else { request.path }
            let mime = if (name == "/app.js") { "text/javascript" } else if (name == "/style.css") { "text/css" } else { "text/html" }
            reply(socket, "200 OK", mime + "; charset=utf-8", File.readFrom(assetRoot + name))
        } else if (request.method == "GET" && request.path.startsWith("/art/") && !imageRoot.isEmpty()) {
            let name = request.path[5..]
            let id = Int64.tryParse(name)
            if (id.isNone() || id.getOrThrow() <= 0 || id.getOrThrow().toString() != name) {
                reply(socket, "404 Not Found", "text/plain", "Not found".toArray())
            } else {
                try { reply(socket, "200 OK", "image/png", File.readFrom(imageRoot + "/${name}.png")) }
                catch (_: Exception) { reply(socket, "404 Not Found", "text/plain", "Not found".toArray()) }
            }
        } else if (request.method == "GET" && request.path == "/state") {
            reply(socket, "200 OK", "application/json", submit(AppEvent(0, 0, "{}")).toArray())
        } else if (request.method == "POST" && request.path.startsWith("/action/")) {
            let parts = request.path.split("/")
            if (parts.size != 4) { throw IllegalArgumentException("Invalid action") }
            let code = Int64.parse(parts[2]); let value = Int64.parse(parts[3])
            if (code < 0 || code > 99 || value < -1 || value > 1000000) { throw IllegalArgumentException("Invalid action bounds") }
            reply(socket, "200 OK", "application/json", submit(AppEvent(code, value, request.body)).toArray())
        } else { reply(socket, "404 Not Found", "text/plain", "Not found".toArray()) }
    }
    func serve(): Unit {
        try {
            while (!synchronized(mutex) { closed }) {
                let socket = listener.accept()
                spawn { =>
                    try { handle(socket) }
                    catch (_: Exception) { try { reply(socket, "400 Bad Request", "text/plain", "Invalid request".toArray()) } catch (_: Exception) {} }
                    finally { socket.close() }
                }
            }
        } catch (_: SocketException) {} finally { close() }
    }
}
