//
//  ExpenseStore.swift
//  ReceiptTracker
//
//  Created by Grace Robinson on 6/28/26.
//

//
//  ExpenseStore.swift
//  ReceiptTracker
//
//  Handles saving, loading, editing, and deleting expenses. Persists to a
//  JSON file in the app's Documents directory so data survives relaunches.
//

import Foundation
import Combine

@MainActor
final class ExpenseStore: ObservableObject {

    @Published private(set) var expenses: [Expense] = []
    @Published var errorMessage: String?

    private let fileURL: URL

    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fileURL = documents.appendingPathComponent("expenses.json")
        load()
    }

    // MARK: - CRUD

    func add(_ expense: Expense) {
        expenses.insert(expense, at: 0)
        save()
    }

    func update(_ expense: Expense) {
        guard let index = expenses.firstIndex(where: { $0.id == expense.id }) else { return }
        expenses[index] = expense
        save()
    }

    func delete(_ expense: Expense) {
        expenses.removeAll { $0.id == expense.id }
        save()
    }

    func delete(at offsets: IndexSet, in filtered: [Expense]) {
        let idsToDelete = offsets.map { filtered[$0].id }
        expenses.removeAll { idsToDelete.contains($0.id) }
        save()
    }

    // MARK: - Derived data

    var total: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    func total(for category: ExpenseCategory) -> Double {
        expenses.filter { $0.category == category }.reduce(0) { $0 + $1.amount }
    }

    func expenses(in category: ExpenseCategory?) -> [Expense] {
        guard let category else { return expenses }
        return expenses.filter { $0.category == category }
    }

    // MARK: - Persistence

    private func save() {
        do {
            let data = try JSONEncoder().encode(expenses)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            errorMessage = "Couldn't save your expenses: \(error.localizedDescription)"
        }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            expenses = []
            return
        }
        do {
            let data = try Data(contentsOf: fileURL)
            expenses = try JSONDecoder().decode([Expense].self, from: data)
        } catch {
            errorMessage = "Couldn't load saved expenses: \(error.localizedDescription)"
            expenses = []
        }
    }
}
