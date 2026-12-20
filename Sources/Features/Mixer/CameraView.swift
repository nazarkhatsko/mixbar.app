import AVFoundation
import SwiftUI
import Platform
import UI

/// The camera tab: a preview on request, and the cameras to pick from.
struct CameraView: View {
    let model: CameraModel
    @Environment(\.appActions) private var actions

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            previewBox
            Divider()
            list
        }
        .padding(14)
        // Leaving the tab or closing the popover turns the camera off.
        .onDisappear { model.stopPreview() }
    }

    // MARK: Preview

    private var previewBox: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.primary.opacity(0.05))
            if model.isPreviewing {
                CameraPreviewLayer(session: model.preview.session)
                    .scaleEffect(x: model.isMirrored ? -1 : 1, y: 1)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(alignment: .bottom) {
                        HStack {
                            mirrorToggle
                            Spacer()
                            Button { model.stopPreview() } label: {
                                Label(L10n.Camera.hidePreview, systemImage: "video.slash.fill")
                            }
                            .buttonStyle(FooterButtonStyle())
                            .background(Capsule().fill(.regularMaterial))
                        }
                        .padding(8)
                    }
            } else {
                placeholder.padding(16)
            }
        }
        .aspectRatio(16 / 9, contentMode: .fit)
    }

    /// Lit while mirrored; off shows you as the other people in a call see you.
    private var mirrorToggle: some View {
        Button {
            model.isMirrored.toggle()
        } label: {
            Label(L10n.Camera.mirror, systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right.fill")
        }
        .buttonStyle(FooterButtonStyle())
        .background(Capsule().fill(model.isMirrored ? AnyShapeStyle(Palette.blue.opacity(0.35)) : AnyShapeStyle(.regularMaterial)))
        .help(L10n.Camera.mirrorHelp)
        .accessibilityAddTraits(model.isMirrored ? .isSelected : [])
    }

    @ViewBuilder
    private var placeholder: some View {
        VStack(spacing: 8) {
            Image(systemName: model.access == .denied ? "video.slash" : "video")
                .font(.system(size: 22))
                .foregroundStyle(.tertiary)
            if model.cameras.isEmpty {
                Text(L10n.Camera.none)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            } else if model.access == .denied {
                Text(L10n.Camera.denied)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Button(L10n.Mixer.openPrivacySettings) { actions.openCameraSettings() }
                    .controlSize(.small)
            } else {
                Button { model.startPreview() } label: {
                    Label(L10n.Camera.showPreview, systemImage: "video.fill")
                }
                .buttonStyle(FooterButtonStyle())
                Text(L10n.Camera.previewNote)
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    // MARK: Cameras

    private var list: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.Camera.list)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
            ForEach(model.cameras) { camera in
                row(camera)
            }
        }
        .animation(.snappy(duration: 0.25), value: model.cameras)
    }

    private func row(_ camera: Camera) -> some View {
        // A choice only when there's more than one camera.
        let selected = camera.id == model.selected?.id && model.cameras.count > 1
        return Button {
            model.select(camera)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: camera.kind.symbol)
                    .font(.system(size: 12))
                    .foregroundStyle(Palette.accent)
                    .frame(width: 18)
                Text(camera.name)
                    .font(.system(size: 12, weight: selected ? .semibold : .regular))
                    .lineLimit(1)
                Spacer()
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Palette.blue)
                    .opacity(selected ? 1 : 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(model.cameras.count < 2)
        .help(model.cameras.count > 1 ? L10n.Camera.pickHelp : "")
    }
}

/// AppKit's preview layer for a capture session.
private struct CameraPreviewLayer: NSViewRepresentable {
    let session: AVCaptureSession

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        view.layer = layer
        view.wantsLayer = true
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {}
}

extension Camera.Kind {
    var symbol: String {
        switch self {
        case .builtIn: "web.camera"
        case .iPhone: "iphone"
        case .external: "video.fill"
        }
    }
}
