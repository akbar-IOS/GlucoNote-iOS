//
//  ContentView.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var profileStore: UserProfileStore

    var body: some View {
        Group {
            if profileStore.hasCompletedSetup {
                HomeView()
            } else {
                ProfileSetupView(profileStore: profileStore)
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(GlucoseStore())
        .environmentObject(UserProfileStore())
}
