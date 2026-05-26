//
//  SettingsViewModel.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var showDeleteConfirmation: Bool = false

    private let glucoseStore: GlucoseStore
    private let profileStore: UserProfileStore
    private let reminderService: ReminderService

    convenience init(
        glucoseStore: GlucoseStore,
        profileStore: UserProfileStore
    ) {
        self.init(
            glucoseStore: glucoseStore,
            profileStore: profileStore,
            reminderService: LocalReminderService()
        )
    }

    init(
        glucoseStore: GlucoseStore,
        profileStore: UserProfileStore,
        reminderService: ReminderService
    ) {
        self.glucoseStore = glucoseStore
        self.profileStore = profileStore
        self.reminderService = reminderService
    }

    var appVersion: String {
        let dict = Bundle.main.infoDictionary
        let version = dict?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = dict?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    func deleteAllData() {
        glucoseStore.deleteAll()
        profileStore.deleteAll()
        Task {
            _ = await reminderService.updateReminder(enabled: false, hour: 0, minute: 0)
        }
    }
}
