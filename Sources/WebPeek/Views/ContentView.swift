import SwiftUI

struct ContentView: View {
    @StateObject private var model = BrowserViewModel()

    var body: some View {
        ZStack {
            // Keep one WKWebView instance alive while switching presentation modes.
            browserSurface
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if !model.isMinimalMode {
                chrome
            }
        }
        .ignoresSafeArea(.all, edges: model.isMinimalMode ? .all : [])
        .animation(.easeInOut(duration: 0.18), value: model.isMinimalMode)
        .background(Color(nsColor: .windowBackgroundColor))
        .overlay(WindowAccessor { model.attach(window: $0) }.frame(width: 0, height: 0))
    }

    private var chrome: some View {
        VStack(spacing: 0) {
            toolbar
            if let errorMessage = model.errorMessage {
                errorBanner(errorMessage)
            }
        }
    }

    private var browserSurface: some View {
        ZStack {
            BrowserWebView(model: model)

            if model.address.isEmpty && !model.isLoading {
                welcomeView
            }
        }
    }

    private var toolbar: some View {
        HStack(spacing: 8) {
            Button(action: model.goBack) {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(.plain)
            .foregroundStyle(model.canGoBack ? .primary : .secondary)
            .disabled(!model.canGoBack)
            .help("后退")

            Button(action: model.goForward) {
                Image(systemName: "chevron.right")
            }
            .buttonStyle(.plain)
            .foregroundStyle(model.canGoForward ? .primary : .secondary)
            .disabled(!model.canGoForward)
            .help("前进")

            HStack(spacing: 7) {
                Image(systemName: model.isLoading ? "arrow.triangle.2.circlepath" : "globe")
                    .foregroundStyle(.secondary)
                TextField("输入网址，例如 apple.com", text: $model.address)
                    .textFieldStyle(.plain)
                    .onSubmit(model.submitAddress)
                if !model.address.isEmpty {
                    Button(action: { model.address = "" }) {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .help("清除地址")
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color(nsColor: .controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 7))

            Button(action: model.submitAddress) {
                Image(systemName: "arrow.right.circle.fill")
            }
            .buttonStyle(.plain)
            .foregroundStyle(.blue)
            .help("打开网址")

            Button(action: model.reload) {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(.plain)
            .foregroundStyle(.primary)
            .disabled(model.address.isEmpty)
            .help("重新加载")

            Divider()
                .frame(height: 18)

            Button(action: model.togglePinned) {
                Image(systemName: model.isPinned ? "pin.fill" : "pin")
            }
            .buttonStyle(.plain)
            .foregroundStyle(model.isPinned ? .blue : .primary)
            .help(model.isPinned ? "取消置顶" : "置顶窗口")

            Button(action: model.toggleMinimalMode) {
                Image(systemName: "rectangle")
            }
            .buttonStyle(.plain)
            .foregroundStyle(.primary)
            .help("切换简洁界面")
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .background(.bar)
        .overlay(alignment: .bottom) {
            if model.isLoading {
                ProgressView()
                    .progressViewStyle(.linear)
                    .controlSize(.small)
            }
        }
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.callout)
                .lineLimit(2)
            Spacer(minLength: 0)
            Button("关闭") { model.errorMessage = nil }
                .buttonStyle(.borderless)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 8)
        .background(Color.orange.opacity(0.12))
    }

    private var welcomeView: some View {
        VStack(spacing: 12) {
            Image(systemName: "safari")
                .font(.system(size: 42))
                .foregroundStyle(.secondary)
            Text("输入网址开始浏览")
                .font(.title3.weight(.medium))
                .foregroundStyle(.secondary)
            Text("支持 HTTP 和 HTTPS 网站")
                .font(.callout)
                .foregroundStyle(.tertiary)
        }
        .allowsHitTesting(false)
    }
}
