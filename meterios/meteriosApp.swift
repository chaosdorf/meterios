//
//  meteriosApp.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI

@main
struct meteriosApp: App {
    private var wcMgr = WCManager()

    var body: some Scene {
        WindowGroup {
            if AccountManager.default.CurrentAccount() == nil {
                UserListView()
            } else {
                MainView().transition(AnyTransition.asymmetric(
                    insertion: .move(edge: .leading),
                    removal: .move(edge: .trailing)
                ))
            }
        }
    }
}
