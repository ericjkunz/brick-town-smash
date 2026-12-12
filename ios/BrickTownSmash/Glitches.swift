import MetricKit
import UIKit
import WebKit

/// Tells us when the game crashes or glitches, without knowing anything about who is playing.
///
/// This replaces Sentry's own kit on purpose. That kit gives every install an ID and talks to Sentry directly,
/// and the privacy policy (2brothersgames.com/privacy.html) promises no device IDs and that no outside service
/// sees a child's IP address. So the app sends only the fields in `report` to our own relay
/// (`relay/glitch-relay.js`), and the relay passes them to Sentry. Do not add an ID, the licence plate, saved
/// progress or anything else about the player. Nothing is saved on the device, and nothing is sent when offline.
@MainActor
final class Glitches: NSObject, WKScriptMessageHandler {
    static let shared = Glitches()

    /// The web address of the relay. While this is empty nothing is ever sent.
    private static let relay = ""

    enum Kind: String {
        case error    // a mistake in the game's code
        case crash    // the app itself closed
        case freeze   // the game stopped answering
        case restart  // iOS stopped the game while it was being played, so it started again
        case picture  // the 3D picture was lost
        case slow     // the game ran very slowly
    }

    private weak var view: WKWebView?
    private var sent = 0
    private var asked: Date?
    private var frozen = false
    private let net: URLSession = {
        let c = URLSessionConfiguration.ephemeral
        c.httpShouldSetCookies = false
        c.httpCookieStorage = nil
        c.urlCache = nil
        return URLSession(configuration: c)
    }()

    private static var address: URL? {
        #if DEBUG
        if let test = ProcessInfo.processInfo.environment["GLITCH_RELAY"] { return URL(string: test) }
        #endif
        return relay.isEmpty ? nil : URL(string: relay)
    }

    // MARK: Watching

    func prepare(_ config: WKWebViewConfiguration) {
        guard Self.address != nil else { return }
        config.userContentController.add(self, name: "glitch")
        config.userContentController.addUserScript(WKUserScript(
            source: Self.watcher, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    }

    func watch(_ view: WKWebView) {
        guard Self.address != nil else { return }
        self.view = view
        MXMetricManager.shared.add(self)
        Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            MainActor.assumeIsolated { Glitches.shared.check() }
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { Glitches.shared.asked = nil }
        }
    }

    /// iOS also stops games that are in the background, which is normal, so only count it during play.
    func gameStopped() {
        asked = nil
        if UIApplication.shared.applicationState == .active {
            report(.restart, "iOS stopped the game while it was open")
        }
    }

    /// Asks the game to answer every few seconds. No answer for 10 seconds means it has frozen.
    private func check() {
        guard let view, UIApplication.shared.applicationState == .active else { asked = nil; return }
        if let asked {
            if !frozen, Date().timeIntervalSince(asked) >= 10 {
                frozen = true
                report(.freeze, "The game stopped answering")
            }
            return
        }
        asked = Date()
        view.evaluateJavaScript("1") { _, _ in
            MainActor.assumeIsolated {
                Glitches.shared.asked = nil
                Glitches.shared.frozen = false
            }
        }
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let m = message.body as? [String: Any], let kind = Kind(rawValue: m["kind"] as? String ?? "") else { return }
        report(kind, m["message"] as? String ?? "", stack: m["stack"] as? String ?? "")
    }

    /// Runs inside the game before anything else loads.
    private static let watcher = """
    (()=>{const seen=new Set();
    const tell=(kind,message,stack)=>{message=String(message||'Unknown');const k=kind+message;
      if(seen.has(k)||seen.size>=5)return;seen.add(k);
      try{webkit.messageHandlers.glitch.postMessage({kind,message,stack:String(stack||'')})}catch(_){}};
    addEventListener('error',e=>{
      if(e.target&&e.target!==window){const u=e.target.src||e.target.href;if(u)tell('error','Could not load '+String(u).split('/').pop());return}
      tell('error',e.message,(e.error&&e.error.stack)||('@'+e.filename+':'+e.lineno+':'+e.colno))},true);
    addEventListener('unhandledrejection',e=>{const r=e.reason;tell('error',r&&r.message?(r.name||'Error')+': '+r.message:r,r&&r.stack)});
    addEventListener('webglcontextlost',()=>{if(!document.hidden)tell('picture','The 3D picture was lost')},true);
    let n=0,t=0,was=0;const tick=now=>{requestAnimationFrame(tick);const gap=now-was;was=now;
      if(gap>2000||document.hidden||!window.__game||!__game.started){n=0;t=now;return}
      n++;if(now-t>=20000){const fps=n*1000/(now-t);if(fps<20)tell('slow','Very slow: under 20 pictures a second');n=0;t=now}};
    document.addEventListener('visibilitychange',()=>{n=0;t=performance.now()});
    requestAnimationFrame(tick)})();
    """

    // MARK: Sending

    private func report(_ kind: Kind, _ message: String, stack: String = "", version: String? = nil) {
        guard let url = Self.address, sent < 8 else { return }
        sent += 1
        let v = ProcessInfo.processInfo.operatingSystemVersion
        let body: [String: String] = [
            "kind": kind.rawValue,
            "message": Self.tidy(message, 200),
            "stack": Self.tidy(stack, 2000),
            "version": version ?? Self.version,
            "device": UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone",
            "ios": "\(v.majorVersion).\(v.minorVersion)",
        ]
        var r = URLRequest(url: url)
        r.httpMethod = "POST"
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        r.setValue("BrickTownSmash", forHTTPHeaderField: "User-Agent")
        r.httpBody = try? JSONSerialization.data(withJSONObject: body)
        net.dataTask(with: r).resume()
    }

    private static let version: String = {
        let i = Bundle.main.infoDictionary
        return "\(i?["CFBundleShortVersionString"] ?? "?") (\(i?["CFBundleVersion"] ?? "?"))"
    }()

    /// Error text can quote saved words, such as the licence plate, so anything in double quotes is removed.
    private static func tidy(_ text: String, _ length: Int) -> String {
        String(text.replacingOccurrences(of: "\"[^\"]*\"?", with: "\"...\"", options: .regularExpression).prefix(length))
    }
}

/// iOS hands over its own note about a crash the next time the app opens.
extension Glitches: MXMetricManagerSubscriber {
    nonisolated func didReceive(_ payloads: [MXDiagnosticPayload]) {
        let crashes = payloads.flatMap { $0.crashDiagnostics ?? [] }.map { c in
            (message: "App crash: type \(c.exceptionType?.stringValue ?? "?"), code \(c.exceptionCode?.stringValue ?? "?"), signal \(c.signal?.stringValue ?? "?")",
             version: "\(c.applicationVersion) (\(c.metaData.applicationBuildVersion))")
        }
        Task { @MainActor in
            for c in crashes { Glitches.shared.report(.crash, c.message, version: c.version) }
        }
    }
}
