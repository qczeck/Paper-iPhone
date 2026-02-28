import SwiftUI

struct ModuleCard: View {
    let title: String
    let icon: String
    @Binding var isEnabled: Bool
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(isEnabled ? Color.primary : Color(.systemGray5))
                    .frame(width: 56, height: 56)
                    .overlay {
                        Image(systemName: icon)
                            .font(.system(size: 22))
                            .foregroundStyle(isEnabled ? Color(.systemBackground) : Color(.systemGray2))
                    }

                if isEnabled {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.green)
                        .background(Circle().fill(Color(.systemBackground)).padding(2))
                        .offset(x: 4, y: -4)
                        .allowsHitTesting(false)
                }
            }

            Text(title)
                .font(.caption)
                .fontWeight(isEnabled ? .semibold : .regular)
                .foregroundStyle(isEnabled ? .primary : .secondary)
        }
        .frame(minHeight: 80)
        .contentShape(Rectangle())
        .onTapGesture {
            isEnabled.toggle()
            if isEnabled {
                action?()
            }
        }
        .sensoryFeedback(.selection, trigger: isEnabled)
    }
}

#Preview("Mixed States") {
    HStack(spacing: 24) {
        ModuleCard(title: "Contacts", icon: "person.2", isEnabled: .constant(true)) { }
        ModuleCard(title: "Calendar", icon: "calendar", isEnabled: .constant(false))
        ModuleCard(title: "Weather", icon: "cloud.sun", isEnabled: .constant(true))
    }
    .padding()
}
