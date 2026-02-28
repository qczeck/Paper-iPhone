import SwiftUI

struct FoldingInstructionsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("How to fold your Paper Phone")
                        .font(.title2)
                        .fontWeight(.bold)

                    instructionStep(
                        number: 1,
                        title: "Print",
                        description: "Print the PDF on a single A4 sheet (landscape orientation). Use grayscale for best results."
                    )

                    instructionStep(
                        number: 2,
                        title: "Fold in half horizontally",
                        description: "Fold the sheet in half along the middle horizontal line, with the print on the outside."
                    )

                    instructionStep(
                        number: 3,
                        title: "Fold accordion-style",
                        description: "Fold along each vertical line, alternating direction (like a fan/accordion). Each panel becomes a page."
                    )

                    instructionStep(
                        number: 4,
                        title: "Your Paper Phone is ready!",
                        description: "The front cover should be on top. Flip through your paper phone like a tiny booklet."
                    )

                    Divider()

                    Text("Tips")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 8) {
                        tip("Use the fold marks at the edges as guides.")
                        tip("A bone folder or credit card helps make crisp folds.")
                        tip("Print on slightly thicker paper for durability.")
                    }
                }
                .padding()
            }
            .navigationTitle("Folding Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func instructionStep(number: Int, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\(number)")
                .font(.title3)
                .fontWeight(.bold)
                .frame(width: 32, height: 32)
                .background(Color.primary)
                .foregroundStyle(Color(.systemBackground))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func tip(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "lightbulb")
                .font(.caption)
                .foregroundStyle(.yellow)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    FoldingInstructionsView()
}
