//
//  GlucoNoteApp.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI

@main
struct GlucoNoteApp: App {
    @StateObject private var glucoseStore = GlucoseStore()
    @StateObject private var profileStore = UserProfileStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(glucoseStore)
                .environmentObject(profileStore)
        }
    }
}
