import SwiftUI

extension PermissionStatus {
    func missingCount(needsSpeech: Bool) -> Int {
        let grants = [microphone, accessibility, screenRecording, !needsSpeech || speechRecognition]
        return grants.filter { !$0 }.count
    }
}

enum PanelPage: String, CaseIterable {
    case model = "Model & API key"
    case voice = "Voice & audio"
    case access = "Privacy & permissions"
    case controls = "Controls & shortcuts"
    case activity = "Activity & usage"

    static func customModelSummary(baseURL: String, model: String, hasKey: Bool) -> String {
        let name = model.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, let url = CustomOpenAIClient.resolvedEndpointURL(from: baseURL),
              (try? CustomOpenAIClient.validateEndpointSecurity(url)) != nil else {
            return "Set up endpoint"
        }
        return hasKey || CustomOpenAIClient.isLocalEndpoint(url) ? name : "Add custom key"
    }

    var icon: String {
        switch self {
        case .model: "cpu"
        case .voice: "mic"
        case .access: "hand.raised"
        case .controls: "command"
        case .activity: "chart.bar"
        }
    }
}

struct PanelColors {
    let dark: Bool

    var canvas: Color { dark ? Color(white: 0.105) : Color(white: 0.965) }
    var surface: Color { dark ? Color(red: 0.15, green: 0.155, blue: 0.18) : .white }
    var line: Color { Color.primary.opacity(dark ? 0.13 : 0.10) }
    var action: Color { Color(red: 0.34, green: 0.30, blue: 0.87) }
    var accent: Color { dark ? Color(red: 0.69, green: 0.66, blue: 1) : action }
    var highlight: Color { accent.opacity(0.12) }
    var ready: Color { dark ? .mint : Color(red: 0.07, green: 0.52, blue: 0.37) }
}

extension View {
    func panelSurface(_ colors: PanelColors, focused: Bool = false) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return background(colors.surface)
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(focused ? colors.accent : colors.line, lineWidth: focused ? 1.5 : 1)
                    .allowsHitTesting(false)
            }
    }
}

struct RunCommandButton: View {
    let text: String
    let action: () -> Void
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let empty = text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let colors = PanelColors(dark: scheme == .dark)
        Button(action: action) {
            Image(systemName: "arrow.up")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(empty ? Color.secondary : .white)
                .frame(width: 29, height: 29)
                .background(empty ? colors.line : colors.action, in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(empty)
        .accessibilityLabel("Run command")
        .help("Run command (Return)")
    }
}

struct PanelRowStyle: ButtonStyle {
    let highlight: Color
    @State private var hovered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(hovered || configuration.isPressed ? highlight : Color.clear)
            .opacity(configuration.isPressed ? 0.72 : 1)
            .onHover { hovered = $0 }
    }
}
