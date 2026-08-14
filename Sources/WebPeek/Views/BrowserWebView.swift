import SwiftUI
import WebKit

struct BrowserWebView: NSViewRepresentable {
    @ObservedObject var model: BrowserViewModel

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.allowsBackForwardNavigationGestures = true
        view.customUserAgent = DesktopUserAgent.chromeMac
        model.attach(webView: view)
        return view
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}
}
