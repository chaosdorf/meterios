//
//  meteriosApp.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI

@main
struct meteriosApp: App {
    @AppStorage("meteHostAddr") private var meteHostAddr = ""
    @AppStorage("meteUserID") private var meteUserID = -1

    var body: some Scene {
        WindowGroup {
            if meteHostAddr == "" || meteUserID == -1 {
                SetupView()
            } else {
                MainView()
            }
        }
    }
}
