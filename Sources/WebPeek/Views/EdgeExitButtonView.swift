import SwiftUI

struct EdgeExitButtonView: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 7, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 14, height: 14)
                .background(Circle().fill(Color.black.opacity(0.86)))
                .overlay(Circle().stroke(Color.white.opacity(0.92), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
        .frame(width: 18, height: 18)
        .contentShape(Circle())
        .help("退出简洁界面")
    }
}
