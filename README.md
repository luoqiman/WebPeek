# WebPeek

一个轻量的原生 macOS 网页窗口工具。输入网址后，网页会在应用内通过 WKWebView 加载，并使用现代 macOS Chrome 桌面标识兼容需要新版浏览器的网站（包括哔哩哔哩）；页面内普通链接、新窗口链接和 `window.open` 链接都会在当前窗口继续打开。窗口可自由缩放到系统允许的最小尺寸，也可以开启置顶，让窗口跨空间显示在其他应用上方。开启简洁界面后，网页占满内容区，窗口右侧外部附着一个小型退出按钮，不再显示地址栏和控制工具栏；按住窗口任意位置拖动即可移动窗口。

## 运行

需要 macOS 13 或更高版本，以及 Xcode 15 或更高版本。

```bash
cd /private/var/www/workflow/mac/video
swift run WebPeek
```

## 构建 `.app`

```bash
./scripts/build-app.sh
open "dist/WebPeek.app"
```

脚本使用本机临时签名，适合本机验证；对外分发时需要使用 Apple Developer 证书签名并完成公证。

## 测试

```bash
swift test
```
# webpeek
# WebPeek
