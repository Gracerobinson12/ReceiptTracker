//
//  TextRecognitionService.swift
//  ReceiptTracker
//
//  Created by Grace Robinson on 6/28/26.
//

//
//  TextRecognitionService.swift
//  ReceiptTracker
//
//  Wraps Apple's Vision framework (VNRecognizeTextRequest) to perform
//  on-device OCR on a receipt photo, then attempts to pull out a likely
//  total amount from the recognized lines.
//

import Foundation
import Vision
import UIKit

enum TextRecognitionError: LocalizedError {
    case invalidImage
    case noTextFound
    case visionFailure(String)

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "That doesn't look like a valid image. Try picking a different photo."
        case .noTextFound:
            return "No text was found in this photo. Try a clearer picture of the receipt."
        case .visionFailure(let message):
            return "Text recognition failed: \(message)"
        }
    }
}

struct RecognitionResult {
    /// Every line of text Vision detected, top to bottom.
    let lines: [String]
    /// Best guess at the receipt's total amount, if one could be parsed.
    let detectedAmount: Double?

    var fullText: String { lines.joined(separator: "\n") }
}

/// Performs on-device text recognition using Vision. No network calls,
/// no third-party SDKs — everything runs locally on the device.
final class TextRecognitionService {

    func recognizeText(in image: UIImage) async throws -> RecognitionResult {
        guard let cgImage = image.cgImage else {
            throw TextRecognitionError.invalidImage
        }

        let lines: [String] = try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: TextRecognitionError.visionFailure(error.localizedDescription))
                    return
                }
                let observations = request.results as? [VNRecognizedTextObservation] ?? []
                let strings = observations.compactMap { $0.topCandidates(1).first?.string }
                continuation.resume(returning: strings)
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: TextRecognitionError.visionFailure(error.localizedDescription))
            }
        }

        guard !lines.isEmpty else {
            throw TextRecognitionError.noTextFound
        }

        return RecognitionResult(lines: lines, detectedAmount: detectLikelyTotal(in: lines))
    }

    /// Heuristic: look for lines mentioning "total" with a dollar amount,
    /// otherwise fall back to the largest dollar amount found anywhere.
    private func detectLikelyTotal(in lines: [String]) -> Double? {
        let amountPattern = #"\$?\s?(\d{1,5}(?:,\d{3})*\.\d{2})"#
        guard let regex = try? NSRegularExpression(pattern: amountPattern) else { return nil }

        func amounts(in text: String) -> [Double] {
            let range = NSRange(text.startIndex..., in: text)
            let matches = regex.matches(in: text, range: range)
            return matches.compactMap { match -> Double? in
                guard let r = Range(match.range(at: 1), in: text) else { return nil }
                let cleaned = text[r].replacingOccurrences(of: ",", with: "")
                return Double(cleaned)
            }
        }

        // First pass: a line containing "total" (but not "subtotal") wins.
        for line in lines {
            let lower = line.lowercased()
            if lower.contains("total"), !lower.contains("subtotal") {
                if let value = amounts(in: line).first {
                    return value
                }
            }
        }

        // Fallback: largest dollar amount found anywhere on the receipt.
        let all = lines.flatMap { amounts(in: $0) }
        return all.max()
    }
}
