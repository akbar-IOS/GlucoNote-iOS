//
//  GlucoseUnit.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation

enum GlucoseUnit: String, Codable, CaseIterable, Identifiable {
    case mgdl = "mg/dL"
    case mmoll = "mmol/L"

    var id: String { rawValue }
    var displayName: String { rawValue }

    /// Physiologically plausible range for a single reading.
    /// Used to reject obviously invalid input.
    var physiologicalRange: ClosedRange<Double> {
        switch self {
        case .mgdl: return 20...600
        case .mmoll: return 1.1...33.3
        }
    }

    /// printf-style format for displaying a value in this unit.
    var formatString: String {
        self == .mmoll ? "%.1f" : "%.0f"
    }

    func convert(_ value: Double, to target: GlucoseUnit) -> Double {
        guard self != target else { return value }
        switch (self, target) {
        case (.mgdl, .mmoll): return value / 18.0182
        case (.mmoll, .mgdl): return value * 18.0182
        default: return value
        }
    }

    /// Converts an integer target-range bound to a target unit, rounded to a sensible whole number.
    /// Used when the user switches glucose unit so their target range stays meaningful.
    func convertBound(_ bound: Int, to target: GlucoseUnit) -> Int {
        guard self != target else { return bound }
        let converted = convert(Double(bound), to: target)
        return Int(converted.rounded())
    }
}
