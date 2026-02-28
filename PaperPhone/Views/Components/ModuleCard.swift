import SwiftUI

struct ModuleCard: View {
    let title: String
    let icon: String
    @Binding var isEnabled: Bool
    var action: (() -> Void)?

    var body: some View {
        Button {
            if isEnabled {
                action?()
            } else {
                isEnabled = true
                action?()
            }
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isEnabled ? Color.primary : Color(.systemGray5))
                        .frame(width: 56, height: 56)

                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundStyle(isEnabled ? Color(.systemBackground) : Color(.systemGray2))
                }

                Text(title)
                    .font(.caption)
                    .fontWeight(isEnabled ? .semibold : .regular)
                    .foregroundStyle(isEnabled ? .primary : .secondary)
            }
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            if isEnabled {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(.green)
                    .offset(x: 4, y: -4)
            }
        }
        .sensoryFeedback(.selection, trigger: isEnabled)
    }
}

#Preview {
    HStack(spacing: 24) {
        ModuleCard(title: "Contacts", icon: "person.2", isEnabled: .constant(true))
        ModuleCard(title: "Calendar", icon: "calendar", isEnabled: .constant(false))
        ModuleCard(title: "Weather", icon: "cloud.sun", isEnabled: .constant(true))
    }
    .padding()
}
