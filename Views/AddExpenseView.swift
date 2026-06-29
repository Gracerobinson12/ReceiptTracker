//
//  AddExpenseView.swift
//  ReceiptTracker
//
//  Created by Grace Robinson on 6/28/26.
//

//
//  AddExpenseView.swift
//  ReceiptTracker
//
//  This is where the user does meaningful work beyond the raw ML output:
//  confirming/editing the detected amount, naming the expense, picking a
//  category, and adding a note. Also reused for editing existing expenses.
//

import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject var store: ExpenseStore
    @Environment(\.dismiss) private var dismiss

    /// Set when creating a new expense from a freshly scanned receipt.
    var prefill: RecognitionResult?
    /// Set when editing an expense that already exists.
    var existingExpense: Expense?

    @State private var title: String
    @State private var amountText: String
    @State private var category: ExpenseCategory
    @State private var note: String
    @State private var date: Date
    @State private var recognizedText: String
    @State private var validationError: String?

    init(prefill: RecognitionResult? = nil, existingExpense: Expense? = nil) {
        self.prefill = prefill
        self.existingExpense = existingExpense

        if let existingExpense {
            _title = State(initialValue: existingExpense.title)
            _amountText = State(initialValue: String(format: "%.2f", existingExpense.amount))
            _category = State(initialValue: existingExpense.category)
            _note = State(initialValue: existingExpense.note)
            _date = State(initialValue: existingExpense.date)
            _recognizedText = State(initialValue: existingExpense.recognizedText)
        } else {
            _title = State(initialValue: "")
            _amountText = State(initialValue: prefill?.detectedAmount.map { String(format: "%.2f", $0) } ?? "")
            _category = State(initialValue: .other)
            _note = State(initialValue: "")
            _date = State(initialValue: Date())
            _recognizedText = State(initialValue: prefill?.fullText ?? "")
        }
    }

    private var isEditing: Bool { existingExpense != nil }

    var body: some View {
        Form {
            if let prefill, prefill.detectedAmount == nil {
                Section {
                    Text("We couldn't automatically detect a total on this receipt. Please enter the amount manually.")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
            }

            Section("Expense") {
                TextField("Title (e.g. Trader Joe's)", text: $title)

                HStack {
                    Text("$")
                    TextField("0.00", text: $amountText)
                        .keyboardType(.decimalPad)
                }

                Picker("Category", selection: $category) {
                    ForEach(ExpenseCategory.allCases) { cat in
                        Label(cat.rawValue, systemImage: cat.iconName).tag(cat)
                    }
                }

                DatePicker("Date", selection: $date, displayedComponents: .date)
            }

            Section("Note (optional)") {
                TextField("Add a note…", text: $note, axis: .vertical)
                    .lineLimit(3...6)
            }

            if !recognizedText.isEmpty {
                Section("Recognized Receipt Text") {
                    Text(recognizedText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if let validationError {
                Section {
                    Text(validationError)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle(isEditing ? "Edit Expense" : "Confirm Expense")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)

        guard !trimmedTitle.isEmpty else {
            validationError = "Please enter a title for this expense."
            return
        }

        guard let amount = Double(amountText), amount > 0 else {
            validationError = "Please enter a valid amount greater than $0."
            return
        }

        if var existingExpense {
            existingExpense.title = trimmedTitle
            existingExpense.amount = amount
            existingExpense.category = category
            existingExpense.note = note
            existingExpense.date = date
            store.update(existingExpense)
        } else {
            let expense = Expense(
                title: trimmedTitle,
                amount: amount,
                category: category,
                note: note,
                date: date,
                recognizedText: recognizedText
            )
            store.add(expense)
        }

        dismiss()
    }
}

#Preview {
    NavigationStack {
        AddExpenseView()
            .environmentObject(ExpenseStore())
    }
}
