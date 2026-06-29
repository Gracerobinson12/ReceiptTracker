//
//  ContentView.swift
//  ReceiptTracker
//
//  Created by Grace Robinson on 6/28/26.
//

//
//  ContentView.swift
//  ReceiptTracker
//
//  Root view — just hosts the main expense list.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ExpenseListView()
    }
}

#Preview {
    ContentView()
        .environmentObject(ExpenseStore())
}
