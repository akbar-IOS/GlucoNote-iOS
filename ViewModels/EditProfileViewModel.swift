//
//  EditProfileViewModel.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation
import Combine

@MainActor
final class EditProfileViewModel: ObservableObject {
    @Published var firstName: String
    @Published var lastName: String
    @Published var selectedUnit: GlucoseUnit
    @Published var targetMinText: String
    @Published var targetMaxText: String
    @Published var reminderEnabled: Bool
    @Published var reminderTime: Date
    @Published var photoData: Data?

    @Published var firstNameError: String?
    @Published var lastNameError: String?
    @Published var rangeError: String?
    @Published var showErrorAlert: Bool = false
    @Published var notificationDeniedAlert: Bool = false

    private let originalProfile: UserProfile
    private let profileStore: UserProfileStore
    private let reminderService: ReminderService

    convenience init(profile: UserProfile, profileStore: UserProfileStore) {
        self.init(
            profile: profile,
            profileStore: profileStore,
            reminderService: LocalReminderService()
        )
    }

    init(
        profile: UserProfile,
        profileStore: UserProfileStore,
        reminderService: ReminderService
    ) {
        self.originalProfile = profile
        self.profileStore = profileStore
        self.reminderService = reminderService

        self.firstName = profile.firstName
        self.lastName = profile.lastName
        self.selectedUnit = profile.unit
        self.targetMinText = "\(profile.targetMin)"
        self.targetMaxText = "\(profile.targetMax)"
        self.reminderEnabled = profile.reminderEnabled
        self.photoData = profile.profilePhotoData

        var components = DateComponents()
        components.hour = profile.reminderHour
        components.minute = profile.reminderMinute
        self.reminderTime = Calendar.current.date(from: components) ?? Date()
    }

    private var targetMinValue: Int? { Int(targetMinText) }
    private var targetMaxValue: Int? { Int(targetMaxText) }

    private var isRangeValid: Bool {
        guard let min = targetMinValue, let max = targetMaxValue else { return false }
        return min > 0 && max > 0 && min < max
    }

    // MARK: - Live error clearing

    func clearFirstNameError() { firstNameError = nil }
    func clearLastNameError() { lastNameError = nil }
    func clearRangeError() { rangeError = nil }

    func sanitizeTargetMin() {
        targetMinText = targetMinText.digitsOnly
        rangeError = nil
    }

    func sanitizeTargetMax() {
        targetMaxText = targetMaxText.digitsOnly
        rangeError = nil
    }

    /// Converts the target range bounds when the user switches glucose unit.
    /// Without this, a target of "180 mg/dL" would stay as "180 mmol/L" and the
    /// risk evaluation would never flag high readings.
    func convertRange(from oldUnit: GlucoseUnit, to newUnit: GlucoseUnit) {
        guard oldUnit != newUnit else { return }
        if let minInt = Int(targetMinText) {
            targetMinText = "\(oldUnit.convertBound(minInt, to: newUnit))"
        }
        if let maxInt = Int(targetMaxText) {
            targetMaxText = "\(oldUnit.convertBound(maxInt, to: newUnit))"
        }
        rangeError = nil
    }

    func removePhoto() { photoData = nil }

    // MARK: - Save

    /// Returns true on success. Side effect: schedules / cancels reminder
    /// and may set notificationDeniedAlert if the system blocks it.
    func save() async -> Bool {
        let trimmedFirst = firstName.trimmed
        let trimmedLast = lastName.trimmed

        if trimmedFirst.isEmpty { firstNameError = "First name cannot be empty." }
        if trimmedLast.isEmpty { lastNameError = "Last name cannot be empty." }

        if !isRangeValid {
            if let min = targetMinValue, let max = targetMaxValue, min >= max {
                rangeError = "Min must be less than Max."
            } else {
                rangeError = "Enter valid positive numbers."
            }
        }

        guard !trimmedFirst.isEmpty,
              !trimmedLast.isEmpty,
              isRangeValid,
              let min = targetMinValue,
              let max = targetMaxValue else {
            showErrorAlert = true
            return false
        }

        let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let hour = components.hour ?? 9
        let minute = components.minute ?? 0

        var updated = originalProfile
        updated.firstName = trimmedFirst
        updated.lastName = trimmedLast
        updated.unit = selectedUnit
        updated.targetMin = min
        updated.targetMax = max
        updated.reminderEnabled = reminderEnabled
        updated.reminderHour = hour
        updated.reminderMinute = minute
        updated.profilePhotoData = photoData

        profileStore.save(updated)

        let result = await reminderService.updateReminder(
            enabled: reminderEnabled,
            hour: hour,
            minute: minute
        )

        if reminderEnabled, result == .denied {
            notificationDeniedAlert = true
            // Save succeeded; the user can still tap Done. Leave dismissal to the View.
        }

        return true
    }
}
