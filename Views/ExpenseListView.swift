//
//  ExpenseListView.swift
//  ReceiptTracker
//
//  Created by Grace Robinson on 6/28/26.
//

//
//  ExpenseListView.swift
//  ReceiptTracker
//
//  Main screen: shows saved expenses grouped with a running total,
//  a category filter, and lets the user manage (edit/delete) records.
//

import SwiftUI

struct ExpenseListView: View {
    @EnvironmentObject var store: ExpenseStore
    @State private var selectedCategory: ExpenseCategory?
    @State private var showingScanner = false

    private var filteredExpenses: [Expense] {
        store.expenses(in: selectedCategory)
    }

    private var filteredTotal: Double {
        filteredExpenses.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                summaryHeader

                categoryFilterBar

                if store.expenses.isEmpty {
                    EmptyStateView(
                        iconName: "receipt",
                        title: "No Expenses Yet",
                        message: "Tap the camera button below to scan your first receipt."
                    )
                } else if filteredExpenses.isEmpty {
                    EmptyStateView(
                        iconName: "line.3.horizontal.decrease.circle",
                        title: "No Expenses in This Category",
                        message: "Try a different filter, or scan a new receipt."
                    )
                } else {
                    List {
                        ForEach(filteredExpenses) { expense in
                            NavigationLink(value: expense) {
                                ExpenseRow(expense: expense)
                            }
                        }
                        .onDelete { offsets in
                            store.delete(at: offsets, in: filteredExpenses)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Expenses")
            .navigationDestination(for: Expense.self) { expense in
                ExpenseDetailView(expense: expense)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingScanner = true
                    } label: {
                        Label("Scan Receipt", systemImage: "camera.fill")
                    }
                }
            }
            .sheet(isPresented: $showingScanner) {
                ScanReceiptView()
                    .environmentObject(store)
            }
            .alert("Something went wrong", isPresented: errorBinding) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(store.errorMessage ?? "")
            }
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { store.errorMessage != nil },
            set: { if !$0 { store.errorMessage = nil } }
        )
    }

    private var summaryHeader: some View {
        VStack(spacing: 4) {
            Text(selectedCategory == nil ? "Total Spent" : "\(selectedCategory!.rawValue) Total")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(filteredTotal, format: .currency(code: "USD"))
                .font(.system(size: 36, weight: .bold, design: .rounded))
            Text("\(filteredExpenses.count) \(filteredExpenses.count == 1 ? "expense" : "expenses")")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(ExpenseCategory.allCases) { category in
                    FilterChip(title: category.rawValue, isSelected: selectedCategory == category) {
                        selectedCategory = selectedCategory == category ? nil : category
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.bottom, 8)
    }
}

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: expense.category.iconName)
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(Color.accentColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.title)
                    .font(.body)
                Text(expense.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(expense.amount, format: .currency(code: "USD"))
                .font(.body)
                .fontWeight(.medium)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ExpenseListView()
        .environmentObject(ExpenseStore())
}
