//
//  ReceiptTrackerApp.swift
//  ReceiptTracker
//
//  Created by Grace Robinson on 6/28/26.
//


//
//  ReceiptTrackerApp.swift
//  ReceiptTracker
//

import SwiftUI

@main
struct ReceiptTrackerApp: App {
    @StateObject private var store = ExpenseStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
