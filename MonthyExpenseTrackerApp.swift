//
//  MonthyExpenseTrackerApp.swift
//  MonthyExpenseTracker
//
//  Created by Mayank Malik on 19/02/26.
//
import SwiftUI
import FirebaseCore

@main
struct MonthyExpenseTrackerApp: App {

    @StateObject var appVM = AppViewModel()
    
    init() {
          FirebaseApp.configure()
      }

    var body: some Scene {

        WindowGroup {

            if appVM.selectedUser != nil {

                DashboardView()

            } else if appVM.loginUser != nil {

                LoginView()

            } else {
                WelcomeView()
            }

        }
        .environmentObject(appVM)

    }

}
