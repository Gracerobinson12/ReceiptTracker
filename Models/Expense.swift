//
//  Expense.swift
//  ReceiptTracker
//
//  Core data model for a single saved expense.
//

import Foundation

enum ExpenseCategory: String, CaseIterable, Codable, Identifiable {
    case groceries = "Groceries"
    case dining = "Dining"
    case transportation = "Transportation"
    case shopping = "Shopping"
    case utilities = "Utilities"
    case entertainment = "Entertainment"
    case other = "Other"

    var id: String { rawValue }

    /// SF Symbol shown next to this category throughout the app.
    var iconName: String {
        switch self {
        case .groceries: return "cart.fill"
        case .dining: return "fork.knife"
        case .transportation: return "car.fill"
        case .shopping: return "bag.fill"
        case .utilities: return "bolt.fill"
        case .entertainment: return "film.fill"
        case .other: return "tag.fill"
        }
    }
}

struct Expense: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var title: String
    var amount: Double
    var category: ExpenseCategory
    var note: String
    var date: Date

    /// The raw text Vision recognized from the receipt photo, kept for reference.
    var recognizedText: String

    init(
        id: UUID = UUID(),
        title: String,
        amount: Double,
        category: ExpenseCategory,
        note: String = "",
        date: Date = Date(),
        recognizedText: String = ""
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.category = category
        self.note = note
        self.date = date
        self.recognizedText = recognizedText
    }
}
