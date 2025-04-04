//
//  meteriosWatchApp.swift
//  meterios-watch
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI

@main
struct meteriosWatchApp: App {
    private var wcMgr = WCManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView(wcMgr)
        }
    }
}
