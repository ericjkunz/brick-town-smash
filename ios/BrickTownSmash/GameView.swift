import SwiftUI
import WebKit

struct GameView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }
    private let cloud = Cloud()

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(GameFiles(), forURLScheme: GameFiles.scheme)
        config.allowsInlineMediaPlayback = true
        // No text selecting: a long thumb press must never turn into the magnifier and steal the joystick.
        config.preferences.isTextInteractionEnabled = false
        // Tells the game it runs as an app, which hides the "Add to Home Screen" tip.
        config.userContentController.addUserScript(WKUserScript(
            source: "Object.defineProperty(navigator,'standalone',{value:true,configurable:true})",
            injectionTime: .atDocumentStart, forMainFrameOnly: true))
        // Stops iPhones enlarging small text in landscape, which pushes the start screen off the bottom.
        config.userContentController.addUserScript(WKUserScript(
            source: "document.documentElement.style.webkitTextSizeAdjust='100%'",
            injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        // The game sends "light", "medium" or "heavy" when the car bumps or smashes something.
        config.userContentController.add(Buzz(), name: "buzz")
        // The grown-up settings ask for our website or privacy policy, after the times question.
        config.userContentController.add(Website(), name: "website")
        // The game hands over its progress to share through iCloud, and gets progress from the family's other devices back.
        config.userContentController.add(cloud, name: "cloud")

        let view = WKWebView(frame: .zero, configuration: config)
        // Web views normally tell every server the type of device and iOS version. This says the same thing on all devices.
        view.customUserAgent = "BrickTownSmash"
        view.navigationDelegate = context.coordinator
        cloud.web = view
        context.coordinator.cloud = cloud
        view.isOpaque = false
        view.backgroundColor = UIColor(named: "Sky")
        view.scrollView.backgroundColor = UIColor(named: "Sky")
        view.scrollView.isScrollEnabled = false
        view.scrollView.bounces = false
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.allowsLinkPreview = false
        #if DEBUG
        view.isInspectable = true
        #endif
        view.load(URLRequest(url: GameFiles.home))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    /// A little phone vibration for bumps and smashes. iPhones only; iPads have no vibration motor.
    final class Buzz: NSObject, WKScriptMessageHandler {
        private let kicks: [String: UIImpactFeedbackGenerator] = [
            "light": UIImpactFeedbackGenerator(style: .light),
            "medium": UIImpactFeedbackGenerator(style: .medium),
            "heavy": UIImpactFeedbackGenerator(style: .heavy),
        ]

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let kind = message.body as? String, let kick = kicks[kind] else { return }
            kick.impactOccurred()
            kick.prepare()
        }
    }

    /// Opens our website or its privacy policy in Safari. The addresses are fixed here, so the game can never open anything else.
    final class Website: NSObject, WKScriptMessageHandler {
        static let pages = [
            "home": URL(string: "https://2brothersgames.com/")!,
            "privacy": URL(string: "https://2brothersgames.com/privacy.html")!,
        ]

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let page = message.body as? String, let url = Self.pages[page] else { return }
            UIApplication.shared.open(url)
        }
    }

    /// Shares game progress (coins, cars, colours, patterns, lands, boosts, plate) between the devices signed in
    /// to the same Apple Account, using iCloud key-value storage. The game decides how to combine it (cloudIn in index.html).
    /// Nothing goes to us: it is stored in the family's own iCloud. Without iCloud it simply stays on this device.
    final class Cloud: NSObject, WKScriptMessageHandler {
        static let key = "progress"
        private let store = NSUbiquitousKeyValueStore.default
        weak var web: WKWebView?

        override init() {
            super.init()
            NotificationCenter.default.addObserver(self, selector: #selector(changed),
                name: NSUbiquitousKeyValueStore.didChangeExternallyNotification, object: store)
            store.synchronize()
        }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let json = message.body as? String, json.utf8.count < 100_000,
                  store.string(forKey: Self.key) != json else { return }
            store.set(json, forKey: Self.key)
        }

        /// Gives the game the progress saved in iCloud. Called when the game has loaded, and when another device changes it.
        func send() {
            guard let web, let json = store.string(forKey: Self.key),
                  let data = try? JSONSerialization.data(withJSONObject: [json]),
                  let list = String(data: data, encoding: .utf8) else { return }
            web.evaluateJavaScript("window.cloudIn&&cloudIn(\(list)[0])")
        }

        @objc private func changed(_ note: Notification) {
            DispatchQueue.main.async { self.send() }
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var cloud: Cloud?

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            cloud?.send()
        }

        /// Only the game itself can load.
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
            decisionHandler(action.request.url?.scheme == GameFiles.scheme ? .allow : .cancel)
        }

        /// iOS can stop the web view when memory is low; start the game again instead of a blank screen.
        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            // iOS also does this in the background, which is normal. Only tell the game's stats if it happened during play.
            let playing = UIApplication.shared.applicationState == .active
            webView.load(URLRequest(url: playing ? GameFiles.restarted : GameFiles.home))
        }
    }
}
