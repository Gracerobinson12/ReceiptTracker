//
//  EmptyStateView.swift
//  ReceiptTracker
//
//  Created by Grace Robinson on 6/28/26.
//

//
//  EmptyStateView.swift
//  ReceiptTracker
//
//  Reusable placeholder shown whenever there's nothing to display —
//  no saved expenses, no text recognized, etc.
//

import SwiftUI

struct EmptyStateView: View {
    let iconName: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    EmptyStateView(
        iconName: "receipt",
        title: "No Expenses Yet",
        message: "Scan a receipt to get started."
    )
}
