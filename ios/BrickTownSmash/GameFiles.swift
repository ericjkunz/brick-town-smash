import Foundation
import WebKit

/// Serves the game to the web view from files inside the app, so it never needs the internet.
/// `index.html` is the same file the website uses. Its two web addresses (three.js and the font)
/// are swapped for the copies bundled in `Web/`. If index.html ever changes either address,
/// update `swaps` (and the bundled file) to match.
final class GameFiles: NSObject, WKURLSchemeHandler {
    static let scheme = "bricktown"
    static let home = URL(string: "bricktown://game/index.html")!
    static let restarted = URL(string: "bricktown://game/index.html?restarted")!

    static let swaps = [
        "https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js": "three.min.js",
        "https://fonts.googleapis.com/css2?family=Fredoka:wght@500;700&display=swap": "fredoka.css",
    ]
    private static let types = [
        "index.html": "text/html; charset=utf-8",
        "three.min.js": "text/javascript; charset=utf-8",
        "fredoka.css": "text/css; charset=utf-8",
        "fredoka.woff2": "font/woff2",
    ]

    private let folder: URL

    init(folder: URL = Bundle.main.resourceURL!) {
        self.folder = folder
    }

    func webView(_ webView: WKWebView, start task: any WKURLSchemeTask) {
        guard let url = task.request.url else { return }
        let name = url.lastPathComponent
        var status = 404
        var body = Data()
        if Self.types[name] != nil, let data = try? Data(contentsOf: folder.appendingPathComponent(name)) {
            status = 200
            body = name == "index.html" ? Self.localised(data) : data
        }
        let headers = [
            "Content-Type": Self.types[name] ?? "text/plain",
            "Content-Length": String(body.count),
            "Access-Control-Allow-Origin": "*",
        ]
        task.didReceive(HTTPURLResponse(url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: headers)!)
        task.didReceive(body)
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: any WKURLSchemeTask) {}

    private static func localised(_ data: Data) -> Data {
        var html = String(decoding: data, as: UTF8.self)
        for (web, local) in swaps {
            assert(html.contains(web), "index.html no longer loads \(web); update GameFiles.swaps")
            html = html.replacingOccurrences(of: web, with: local)
        }
        return Data(html.utf8)
    }
}
