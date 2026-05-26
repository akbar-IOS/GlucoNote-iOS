//
//  HomeViewModel.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation

/// Stateless presenter over the shared stores. Re-built on each render;
/// SwiftUI redraws when the underlying ObservableObjects publish.
@MainActor
struct HomeViewModel {
    let glucoseStore: GlucoseStore
    let profileStore: UserProfileStore
    let reminderService: ReminderService

    init(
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

    var profile: UserProfile? { profileStore.profile }
    var latestReading: GlucoseReading? { glucoseStore.latest }
    var hasReadings: Bool { !glucoseStore.readings.isEmpty }

    /// Weekly average expressed in the profile's currently selected unit.
    var weeklyAverage: Double? {
        guard let unit = profile?.unit else { return nil }
        return glucoseStore.weeklyAverage(in: unit)
    }

    var greetingTitle: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good Morning" }
        if hour < 17 { return "Good Afternoon" }
        return "Good Evening"
    }

    var lastSevenDays: [Date] {
        let calendar = Calendar.current
        return (0..<7)
            .compactMap { calendar.date(byAdding: .day, value: -$0, to: Date()) }
            .reversed()
    }

    /// Latest reading converted to the profile's current unit. Avoids unit drift
    /// when the user later changes their preferred display unit.
    var latestDisplayValue: (value: Double, unit: GlucoseUnit)? {
        guard let reading = latestReading, let profile else { return nil }
        return (reading.value(in: profile.unit), profile.unit)
    }

    var latestStatus: GlucoseStatus? {
        guard let display = latestDisplayValue, let profile else { return nil }
        return GlucoseStatus.evaluate(
            value: display.value,
            targetMin: profile.targetMin,
            targetMax: profile.targetMax,
            unit: profile.unit
        )
    }

    var isHighRisk: Bool {
        latestStatus == .high
    }

    func hasReading(on date: Date) -> Bool {
        glucoseStore.hasReading(on: date)
    }

    func dayLabel(for date: Date) -> String {
        Calendar.current.isDateInToday(date) ? "Today" : date.shortWeekdayString
    }

    func refreshReminderIfNeeded() {
        guard let profile, profile.reminderEnabled else { return }
        Task {
            _ = await reminderService.updateReminder(
                enabled: true,
                hour: profile.reminderHour,
                minute: profile.reminderMinute
            )
        }
    }
}
