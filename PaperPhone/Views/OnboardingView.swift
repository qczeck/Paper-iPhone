import SwiftUI

struct OnboardingView: View {
    @Environment(AppState.self) private var appState
    @State private var name = ""

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            VStack(spacing: 16) {
                Image(systemName: "doc.text")
                    .font(.system(size: 60))
                    .foregroundStyle(.primary)

                Text("Paper Phone")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Take a break from your digital world.\nPrint the essentials on paper.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {
                Text("What's your first name?")
                    .font(.headline)

                TextField("Your name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 260)
            }

            Spacer()

            Button {
                appState.userName = name.trimmingCharacters(in: .whitespaces)
                appState.hasCompletedOnboarding = true
            } label: {
                Text("Get Started")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(name.trimmingCharacters(in: .whitespaces).isEmpty ? Color.gray : Color.primary)
                    .foregroundStyle(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
        .padding()
    }
}

#Preview {
    OnboardingView()
        .environment(AppState())
}
