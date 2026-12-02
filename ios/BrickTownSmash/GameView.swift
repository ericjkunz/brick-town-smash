import SwiftUI
import WebKit

struct GameView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(GameFiles(), forURLScheme: GameFiles.scheme)
        config.allowsInlineMediaPlayback = true
        // Tells the game it runs as an app, which hides the "Add to Home Screen" tip.
        config.userContentController.addUserScript(WKUserScript(
            source: "Object.defineProperty(navigator,'standalone',{value:true,configurable:true})",
            injectionTime: .atDocumentStart, forMainFrameOnly: true))
        // Stops iPhones enlarging small text in landscape, which pushes the start screen off the bottom.
        config.userContentController.addUserScript(WKUserScript(
            source: "document.documentElement.style.webkitTextSizeAdjust='100%'",
            injectionTime: .atDocumentEnd, forMainFrameOnly: true))

        let view = WKWebView(frame: .zero, configuration: config)
        view.navigationDelegate = context.coordinator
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

    final class Coordinator: NSObject, WKNavigationDelegate {
        /// Only the game itself can load: no websites, no links out.
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
            decisionHandler(action.request.url?.scheme == GameFiles.scheme ? .allow : .cancel)
        }

        /// iOS can stop the web view when memory is low; start the game again instead of a blank screen.
        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            webView.load(URLRequest(url: GameFiles.home))
        }
    }
}
