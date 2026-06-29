//
//  ExpenseDetailView.swift
//  ReceiptTracker
//
//  Created by Grace Robinson on 6/28/26.
//

//
//  ExpenseDetailView.swift
//  ReceiptTracker
//
//  Detail screen for a single saved expense — lets the user edit it or
//  delete it. Satisfies the "manage saved information" requirement.
//

import SwiftUI

struct ExpenseDetailView: View {
    @EnvironmentObject var store: ExpenseStore
    @Environment(\.dismiss) private var dismiss

    let expense: Expense
    @State private var showingEdit = false
    @State private var showingDeleteConfirmation = false

    /// Always read the freshest copy from the store, in case it was edited.
    private var currentExpense: Expense {
        store.expenses.first(where: { $0.id == expense.id }) ?? expense
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Label(currentExpense.category.rawValue, systemImage: currentExpense.category.iconName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(currentExpense.title)
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text(currentExpense.amount, format: .currency(code: "USD"))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text(currentExpense.date, style: .date)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            if !currentExpense.note.isEmpty {
                Section("Note") {
                    Text(currentExpense.note)
                }
            }

            if !currentExpense.recognizedText.isEmpty {
                Section("Recognized Receipt Text") {
                    Text(currentExpense.recognizedText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Button {
                    showingEdit = true
                } label: {
                    Label("Edit Expense", systemImage: "pencil")
                }

                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Delete Expense", systemImage: "trash")
                }
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingEdit) {
            NavigationStack {
                AddExpenseView(existingExpense: currentExpense)
            }
            .environmentObject(store)
        }
        .confirmationDialog(
            "Delete this expense?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                store.delete(currentExpense)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

#Preview {
    NavigationStack {
        ExpenseDetailView(expense: Expense(title: "Trader Joe's", amount: 42.17, category: .groceries))
            .environmentObject(ExpenseStore())
    }
}
