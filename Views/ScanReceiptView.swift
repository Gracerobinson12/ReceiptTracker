//
//  ScanReceiptView.swift
//  ReceiptTracker
//
//  Created by Grace Robinson on 6/28/26.
//

//
//  ScanReceiptView.swift
//  ReceiptTracker
//
//  Entry point for the ML feature: lets the user pick a receipt photo,
//  runs on-device Vision text recognition on it, and hands the result
//  off to AddExpenseView for the user to confirm/edit before saving.
//

import SwiftUI

struct ScanReceiptView: View {
    @EnvironmentObject var store: ExpenseStore
    @Environment(\.dismiss) private var dismiss

    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var isRecognizing = false
    @State private var recognitionError: String?
    @State private var result: RecognitionResult?

    private let recognizer = TextRecognitionService()

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let selectedImage {
                    Image(uiImage: selectedImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 280)
                        .cornerRadius(12)
                        .padding(.horizontal)
                } else {
                    EmptyStateView(
                        iconName: "receipt",
                        title: "Scan a Receipt",
                        message: "Pick a photo of a receipt. We'll read the text on your device and pull out the total automatically."
                    )
                }

                if isRecognizing {
                    ProgressView("Reading receipt…")
                }

                if let recognitionError {
                    Text(recognitionError)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Spacer()

                Button {
                    showingImagePicker = true
                } label: {
                    Label(selectedImage == nil ? "Choose Photo" : "Choose a Different Photo", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .padding(.horizontal)
            }
            .padding(.top)
            .navigationTitle("New Receipt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker { image in
                    selectedImage = image
                    runRecognition(on: image)
                }
            }
            .navigationDestination(item: $result) { result in
                AddExpenseView(prefill: result)
            }
        }
    }

    private func runRecognition(on image: UIImage) {
        recognitionError = nil
        isRecognizing = true

        Task {
            do {
                let recognized = try await recognizer.recognizeText(in: image)
                isRecognizing = false
                result = recognized
            } catch {
                isRecognizing = false
                recognitionError = (error as? TextRecognitionError)?.errorDescription ?? error.localizedDescription
            }
        }
    }
}

// Allows passing a RecognitionResult through navigationDestination(item:).
extension RecognitionResult: Identifiable, Hashable {
    var id: String { fullText }

    static func == (lhs: RecognitionResult, rhs: RecognitionResult) -> Bool {
        lhs.fullText == rhs.fullText
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(fullText)
    }
}

#Preview {
    ScanReceiptView()
        .environmentObject(ExpenseStore())
}
