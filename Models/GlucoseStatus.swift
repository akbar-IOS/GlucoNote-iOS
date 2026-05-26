//
//  GlucoseStatus.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI

enum GlucoseStatus {
    case inRange
    case slightlyAbove
    case high

    static func evaluate(
        value: Double,
        targetMin: Int,
        targetMax: Int,
        unit: GlucoseUnit
    ) -> GlucoseStatus {
        let maxDouble = Double(targetMax)
        let yellowThreshold: Double = unit == .mmoll ? maxDouble + 1.7 : maxDouble + 30

        if value >= Double(targetMin) && value <= maxDouble {
            return .inRange
        }
        if value <= yellowThreshold {
            return .slightlyAbove
        }
        return .high
    }

    var color: Color {
        switch self {
        case .inRange: return .green
        case .slightlyAbove: return .orange
        case .high: return .red
        }
    }
}
