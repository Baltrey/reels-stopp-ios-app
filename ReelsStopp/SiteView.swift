import SwiftUI
import UIKit
import WebKit

struct SiteView: UIViewRepresentable {
    let url: URL
    let usage: UsageStore

    func makeCoordinator() -> Coordinator { Coordinator(usage: usage) }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true

        let controller = configuration.userContentController
        controller.addUserScript(WKUserScript(
            source: Self.blockerScript,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        ))
        controller.addScriptMessageHandler(context.coordinator, contentWorld: .page, name: "reelsStopp")

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    private static let blockerScript: String = {
        guard let file = Bundle.main.url(forResource: "blocker", withExtension: "js"),
              let source = try? String(contentsOf: file, encoding: .utf8) else {
            fatalError("blocker.js saknas i appen")
        }
        return source
    }()

    @MainActor
    final class Coordinator: NSObject, WKScriptMessageHandlerWithReply, WKUIDelegate {
        private let usage: UsageStore

        init(usage: UsageStore) { self.usage = usage }

        func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage,
            replyHandler: @escaping (Any?, String?) -> Void
        ) {
            guard let body = message.body as? [String: Any],
                  let watching = body["watching"] as? Bool,
                  let elapsed = body["elapsed"] as? Double else {
                replyHandler(nil, "Ogiltigt meddelande")
                return
            }
            replyHandler(usage.tick(watching: watching, elapsed: elapsed), nil)
        }

        // Länkar som vill öppna ett nytt fönster öppnas i Safari.
        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if let url = navigationAction.request.url, url.scheme == "https" {
                UIApplication.shared.open(url)
            }
            return nil
        }
    }
}
