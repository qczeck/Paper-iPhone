import SwiftUI
import PDFKit

struct PreviewView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var pdfData: Data?
    @State private var isLoading = true
    @State private var showingPrintOptions = false
    @State private var showingShareSheet = false

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Generating your paper phone...")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                } else if let pdfData {
                    PDFPreviewRepresentable(data: pdfData)
                        .ignoresSafeArea(edges: .bottom)
                } else {
                    ContentUnavailableView(
                        "Generation Failed",
                        systemImage: "exclamationmark.triangle",
                        description: Text("Could not generate your paper phone. Please try again.")
                    )
                }
            }
            .navigationTitle("Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItemGroup(placement: .bottomBar) {
                    if pdfData != nil {
                        Button {
                            printPDF()
                        } label: {
                            Label("Print", systemImage: "printer")
                        }

                        Spacer()

                        Button {
                            showingShareSheet = true
                        } label: {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                if let pdfData {
                    ShareSheet(items: [pdfData])
                }
            }
        }
        .task {
            let generator = PDFGenerator(appState: appState)
            let data = await generator.generate()
            pdfData = data
            appState.generatedPDFData = data
            isLoading = false
        }
    }

    private func printPDF() {
        guard let pdfData else { return }
        let printController = UIPrintInteractionController.shared
        let printInfo = UIPrintInfo(dictionary: nil)
        printInfo.jobName = "\(appState.userName)'s Paper Phone"
        printInfo.outputType = .grayscale
        printInfo.orientation = .landscape
        printController.printInfo = printInfo
        printController.printingItem = pdfData
        printController.present(animated: true)
    }
}

// MARK: - PDF Preview UIKit Bridge

struct PDFPreviewRepresentable: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.document = PDFDocument(data: data)
        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        uiView.document = PDFDocument(data: data)
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    PreviewView()
        .environment(AppState.preview)
}
