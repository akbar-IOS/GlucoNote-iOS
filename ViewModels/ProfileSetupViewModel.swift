//
//  ProfileSetupViewModel.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation
import Combine

@MainActor
final class ProfileSetupViewModel: ObservableObject {
    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var ageText: String = ""
    @Published var selectedUnit: GlucoseUnit = .mgdl
    @Published var targetMinText: String = "70"
    @Published var targetMaxText: String = "180"
    @Published var reminderEnabled: Bool = false
    @Published var photoData: Data?
    @Published var disclaimerAcknowledged: Bool = false

    @Published var didAttemptSubmit: Bool = false
    @Published var showingAlert: Bool = false
    @Published var alertMessage: String = ""

    private let profileStore: UserProfileStore
    private let reminderService: ReminderService

    convenience init(profileStore: UserProfileStore) {
        self.init(profileStore: profileStore, reminderService: LocalReminderService())
    }

    init(
        profileStore: UserProfileStore,
        reminderService: ReminderService
    ) {
        self.profileStore = profileStore
        self.reminderService = reminderService
    }

    // MARK: - Parsed values

    private var ageValue: Int? { Int(ageText) }
    private var targetMinValue: Int? { Int(targetMinText) }
    private var targetMaxValue: Int? { Int(targetMaxText) }

    // MARK: - Validation

    var isFirstNameValid: Bool { !firstName.isBlank }
    var isLastNameValid: Bool { !lastName.isBlank }

    var ageError: String? {
        guard !ageText.isEmpty else { return nil }
        guard let value = ageValue, (1...120).contains(value) else {
            return "Please enter a valid age (1–120)."
        }
        return nil
    }

    var isAgeValid: Bool {
        !ageText.isEmpty && ageError == nil
    }

    var rangeError: String? {
        guard !targetMinText.isEmpty || !targetMaxText.isEmpty else { return nil }
        guard let min = targetMinValue, let max = targetMaxValue else {
            return "Please enter valid numbers for target range."
        }
        guard min > 0, max > 0 else { return "Target range must be positive." }
        guard min < max else { return "Target Min must be less than Target Max." }
        return nil
    }

    var isRangeValid: Bool {
        !targetMinText.isEmpty && !targetMaxText.isEmpty && rangeError == nil
    }

    var isFormValid: Bool {
        isFirstNameValid &&
        isLastNameValid &&
        isAgeValid &&
        isRangeValid &&
        disclaimerAcknowledged
    }

    // MARK: - Sanitization

    func sanitizeAge() { ageText = ageText.digitsOnly }
    func sanitizeTargetMin() { targetMinText = targetMinText.digitsOnly }
    func sanitizeTargetMax() { targetMaxText = targetMaxText.digitsOnly }

    /// Converts the target range bounds when the user switches glucose unit.
    func convertRange(from oldUnit: GlucoseUnit, to newUnit: GlucoseUnit) {
        guard oldUnit != newUnit else { return }
        if let minInt = Int(targetMinText) {
            targetMinText = "\(oldUnit.convertBound(minInt, to: newUnit))"
        }
        if let maxInt = Int(targetMaxText) {
            targetMaxText = "\(oldUnit.convertBound(maxInt, to: newUnit))"
        }
    }

    func removePhoto() { photoData = nil }

    // MARK: - Submit

    /// Returns true on success.
    func submit() -> Bool {
        didAttemptSubmit = true

        guard isFormValid,
              let age = ageValue,
              let min = targetMinValue,
              let max = targetMaxValue else {
            alertMessage = disclaimerAcknowledged
                ? "Please fix the highlighted fields before continuing."
                : "Please acknowledge the medical disclaimer to continue."
            showingAlert = true
            return false
        }

        let profile = UserProfile(
            firstName: firstName.trimmed,
            lastName: lastName.trimmed,
            age: age,
            unit: selectedUnit,
            targetMin: min,
            targetMax: max,
            reminderEnabled: reminderEnabled,
            profilePhotoData: photoData
        )

        profileStore.save(profile)

        if reminderEnabled {
            Task {
                _ = await reminderService.updateReminder(
                    enabled: true,
                    hour: profile.reminderHour,
                    minute: profile.reminderMinute
                )
            }
        }
        return true
    }
}
