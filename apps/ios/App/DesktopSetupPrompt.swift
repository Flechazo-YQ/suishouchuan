import SwiftUI
import UIKit

struct DesktopSetupPrompt: View {
    static let downloadURL = URL(string: "https://flechazo-yq.github.io/suishouchuan/download/")!
    let dismiss: () -> Void
    let pair: () -> Void

    @State private var sharing = false
    @State private var copied = false

    var body: some View {
        GeometryReader { space in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "desktopcomputer").font(.title).foregroundColor(cameraAccent)
                            .accessibilityHidden(true)
                        Spacer()
                        Button("Not Now", action: dismiss)
                            .foregroundColor(.secondary).frame(minHeight: 44)
                    }
                    Text("Set up your computer").font(.title2.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("Send this link to your computer to install CtrlV for Windows or CommandV for Mac.")
                    Text("On your computer, select “＋ 配对手机” (Pair Phone). Then scan its QR code with CommandC.")
                        .font(.subheadline).foregroundColor(.secondary)
                    Button { sharing = true } label: {
                        Label("Share Download Link", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }.buttonStyle(.borderedProminent).tint(cameraAccent).foregroundColor(.black)
                    Button {
                        UIPasteboard.general.string = Self.downloadURL.absoluteString
                        copied = true
                    } label: {
                        let title: LocalizedStringKey = copied ? "Link Copied" : "Copy Download Link"
                        Label(title, systemImage: copied ? "checkmark" : "doc.on.doc")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }.buttonStyle(.bordered).tint(cameraAccent)
                    Button("Already installed? Pair computer", action: pair)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .padding(22)
                .frame(maxWidth: 370)
                .background(RoundedRectangle(cornerRadius: 22).fill(Color(white: 0.12)))
                .padding(16)
                .frame(maxWidth: .infinity, minHeight: space.size.height)
            }
        }
        .background(Color.black.opacity(0.72).ignoresSafeArea())
        .foregroundColor(.white).preferredColorScheme(.dark)
        .accessibilityAddTraits(.isModal)
        .sheet(isPresented: $sharing) { DesktopDownloadShareSheet() }
    }
}

private struct DesktopDownloadShareSheet: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [DesktopSetupPrompt.downloadURL], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
