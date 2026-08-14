import AppKit
import Foundation
import SwiftUI
import WebKit

@MainActor
final class BrowserViewModel: NSObject, ObservableObject {
    @Published var address = ""
    @Published private(set) var pageTitle = "WebPeek"
    @Published private(set) var isLoading = false
    @Published private(set) var canGoBack = false
    @Published private(set) var canGoForward = false
    @Published var errorMessage: String?
    @Published private(set) var isPinned = false
    @Published private(set) var isMinimalMode = false

    private weak var webView: WKWebView?
    private weak var window: NSWindow?
    private let windowDragController = WindowDragController()
    private var exitPanel: NSPanel?

    func attach(webView: WKWebView) {
        self.webView = webView
        webView.navigationDelegate = self
        webView.uiDelegate = self
        syncNavigationState()
    }

    func attach(window: NSWindow) {
        self.window = window
        // Let AppKit reduce the content area to the smallest size supported by the title bar.
        window.minSize = NSSize(width: 1, height: 1)
        window.title = "WebPeek"
        window.isRestorable = false
        window.isMovableByWindowBackground = true
        window.delegate = self
        windowDragController.attach(to: window)
        applyWindowLevel()
        applyMinimalWindowAppearance()
    }

    func submitAddress() {
        guard let url = URLNormalizer.normalize(address) else {
            errorMessage = "请输入有效的网址，例如 https://www.apple.com"
            return
        }

        address = url.absoluteString
        errorMessage = nil
        webView?.load(URLRequest(url: url))
    }

    func goBack() {
        webView?.goBack()
    }

    func goForward() {
        webView?.goForward()
    }

    func reload() {
        errorMessage = nil
        webView?.reload()
    }

    func togglePinned() {
        isPinned.toggle()
        applyWindowLevel()
    }

    func toggleMinimalMode() {
        isMinimalMode.toggle()
        applyMinimalWindowAppearance()
    }

    private func applyWindowLevel() {
        guard let window else { return }
        window.level = isPinned ? .floating : .normal
        window.collectionBehavior = isPinned
            ? [.canJoinAllSpaces, .fullScreenAuxiliary]
            : [.managed]
        exitPanel?.level = window.level
    }

    private func applyMinimalWindowAppearance() {
        guard let window else { return }

        if isMinimalMode {
            let controls: [NSWindow.ButtonType] = [.closeButton, .miniaturizeButton, .zoomButton]
            controls.forEach { window.standardWindowButton($0)?.isHidden = true }
            window.titleVisibility = .hidden
            window.titlebarAppearsTransparent = true
            window.styleMask.insert(.fullSizeContentView)
            window.styleMask.remove(.titled)
            showExitPanel()
        } else {
            hideExitPanel()
            window.styleMask.insert(.titled)
            window.styleMask.remove(.fullSizeContentView)
            window.titleVisibility = .visible
            window.titlebarAppearsTransparent = false
            let controls: [NSWindow.ButtonType] = [.closeButton, .miniaturizeButton, .zoomButton]
            controls.forEach { window.standardWindowButton($0)?.isHidden = false }
        }
    }

    private func showExitPanel() {
        guard let window else { return }

        if exitPanel == nil {
            let panel = NSPanel(
                contentRect: NSRect(x: 0, y: 0, width: 18, height: 18),
                styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered,
                defer: false
            )
            panel.isOpaque = false
            panel.backgroundColor = .clear
            panel.hasShadow = false
            panel.hidesOnDeactivate = false
            panel.becomesKeyOnlyIfNeeded = true
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            panel.contentView = NSHostingView(rootView: EdgeExitButtonView { [weak self] in
                self?.toggleMinimalMode()
            })
            exitPanel = panel
            window.addChildWindow(panel, ordered: .above)
        }

        positionExitPanel()
        exitPanel?.orderFront(nil)
    }

    private func positionExitPanel() {
        guard let window, let exitPanel else { return }
        let frame = window.frame
        let panelSize = exitPanel.frame.size
        exitPanel.setFrameOrigin(NSPoint(
            x: frame.maxX + 2,
            y: frame.midY - panelSize.height / 2
        ))
    }

    private func hideExitPanel() {
        guard let exitPanel else { return }
        window?.removeChildWindow(exitPanel)
        exitPanel.orderOut(nil)
        self.exitPanel = nil
    }

    private func syncNavigationState() {
        canGoBack = webView?.canGoBack ?? false
        canGoForward = webView?.canGoForward ?? false
    }
}

extension BrowserViewModel: WKNavigationDelegate {
    nonisolated func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        Task { @MainActor in
            self.isLoading = true
            self.errorMessage = nil
            self.syncNavigationState()
        }
    }

    nonisolated func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        Task { @MainActor in
            self.isLoading = false
            self.syncNavigationState()
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Task { @MainActor in
            self.isLoading = false
            self.pageTitle = webView.title?.isEmpty == false ? webView.title! : "WebPeek"
            self.address = webView.url?.absoluteString ?? self.address
            self.syncNavigationState()
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        report(error, webView: webView)
    }

    nonisolated func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        report(error, webView: webView)
    }

    nonisolated private func report(_ error: Error, webView: WKWebView) {
        guard (error as NSError).code != NSURLErrorCancelled else { return }
        Task { @MainActor in
            self.isLoading = false
            self.errorMessage = "网页加载失败：\(error.localizedDescription)"
            self.syncNavigationState()
        }
    }
}

extension BrowserViewModel: WKUIDelegate {
    // Keep target="_blank" and window.open links inside this single-window app.
    @MainActor
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        guard navigationAction.targetFrame == nil else { return nil }

        let request = navigationAction.request
        Task { @MainActor in
            webView.load(request)
        }
        return nil
    }
}

extension BrowserViewModel: NSWindowDelegate {
    func windowDidMove(_ notification: Notification) {
        positionExitPanel()
    }

    func windowDidResize(_ notification: Notification) {
        positionExitPanel()
    }

    func windowWillClose(_ notification: Notification) {
        hideExitPanel()
        windowDragController.stop()
    }
}
