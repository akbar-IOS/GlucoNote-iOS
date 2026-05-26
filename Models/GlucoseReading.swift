//
//  GlucoseReading.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation

struct GlucoseReading: Codable, Identifiable, Hashable {
    let id: UUID
    let value: Double
    let date: Date
    var note: String?
    let unit: GlucoseUnit

    init(
        id: UUID = UUID(),
        value: Double,
        date: Date = Date(),
        note: String? = nil,
        unit: GlucoseUnit
    ) {
        self.id = id
        self.value = value
        self.date = date
        self.note = note
        self.unit = unit
    }

    /// Returns the reading value expressed in the requested unit,
    /// converting from the reading's stored unit if needed.
    func value(in targetUnit: GlucoseUnit) -> Double {
        unit.convert(value, to: targetUnit)
    }
}
