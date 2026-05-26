//
//  AddReadingViewModel.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation
import Combine

@MainActor
final class AddReadingViewModel: ObservableObject {
    @Published var valueText: String = ""
    @Published var readingDate: Date = Date()
    @Published var showError: Bool = false

    let unit: GlucoseUnit
    private let glucoseStore: GlucoseStore

    init(unit: GlucoseUnit, glucoseStore: GlucoseStore) {
        self.unit = unit
        self.glucoseStore = glucoseStore
    }

    /// Locale-aware parser. Accepts both "5.6" and "5,6".
    private var parsedValue: Double? {
        let trimmed = valueText.trimmed
        guard !trimmed.isEmpty else { return nil }

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = .current
        if let number = formatter.number(from: trimmed) {
            return number.doubleValue
        }
        // Fallback: tolerate the opposite separator.
        return Double(trimmed.replacingOccurrences(of: ",", with: "."))
    }

    var isValid: Bool {
        guard let value = parsedValue, value > 0 else { return false }
        return unit.physiologicalRange.contains(value)
    }

    var errorMessage: String? {
        guard showError else { return nil }
        if parsedValue == nil {
            return "Please enter a valid number."
        }
        if let value = parsedValue, !unit.physiologicalRange.contains(value) {
            let range = unit.physiologicalRange
            return String(
                format: "Value must be between \(unit.formatString) and \(unit.formatString) \(unit.displayName).",
                range.lowerBound, range.upperBound
            )
        }
        return "Please enter a valid positive number."
    }

    /// Maximum allowed reading date (clamped to "now" so future dates are rejected).
    var maxDate: Date { Date() }

    /// Returns true on success.
    func save() -> Bool {
        guard isValid, let value = parsedValue else {
            showError = true
            return false
        }
        // Reject any future date that may have been set before the picker was constrained.
        let safeDate = min(readingDate, Date())
        let reading = GlucoseReading(value: value, date: safeDate, unit: unit)
        glucoseStore.add(reading)
        return true
    }
}
