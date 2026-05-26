//
//  ReminderService.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation
import UserNotifications

enum ReminderAuthorizationResult {
    case authorized
    case denied
    case notDetermined
    case failed
}

protocol ReminderService {
    func updateReminder(enabled: Bool, hour: Int, minute: Int) async -> ReminderAuthorizationResult
}

struct LocalReminderService: ReminderService {
    private let identifier = "glucoseReminder"
    private let center = UNUserNotificationCenter.current()

    func updateReminder(enabled: Bool, hour: Int, minute: Int) async -> ReminderAuthorizationResult {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        guard enabled else { return .authorized }

        let currentSettings = await center.notificationSettings()
        switch currentSettings.authorizationStatus {
        case .denied:
            return .denied
        case .notDetermined:
            do {
                let granted = try await center.requestAuthorization(options: [.alert, .sound])
                guard granted else { return .denied }
            } catch {
                return .failed
            }
        case .authorized, .provisional, .ephemeral:
            break
        @unknown default:
            break
        }

        let content = UNMutableNotificationContent()
        content.title = "GlucoNote"
        content.body = "Time to check your glucose."
        content.sound = .default

        var date = DateComponents()
        date.hour = hour
        date.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
            return .authorized
        } catch {
            return .failed
        }
    }
}
