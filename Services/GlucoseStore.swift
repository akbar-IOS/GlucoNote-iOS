//
//  GlucoseStore.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation
import Combine

@MainActor
final class GlucoseStore: ObservableObject {
    @Published private(set) var readings: [GlucoseReading] = []

    private let repository: GlucoseRepository

    convenience init() {
        self.init(repository: UserDefaultsGlucoseRepository())
    }

    init(repository: GlucoseRepository) {
        self.repository = repository
        self.readings = repository.loadAll().sorted { $0.date > $1.date }
    }

    func add(_ reading: GlucoseReading) {
        var list = readings
        list.append(reading)
        list.sort { $0.date > $1.date }
        readings = list
        repository.saveAll(readings)
    }

    func delete(id: UUID) {
        readings.removeAll { $0.id == id }
        repository.saveAll(readings)
    }

    func deleteAll() {
        readings = []
        repository.deleteAll()
    }

    func readings(on date: Date) -> [GlucoseReading] {
        let calendar = Calendar.current
        return readings
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.date > $1.date }
    }

    func hasReading(on date: Date) -> Bool {
        !readings(on: date).isEmpty
    }

    func weeklyReadings(days: Int = 7) -> [GlucoseReading] {
        let start = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return readings.filter { $0.date >= start }
    }

    /// Weekly average, expressed in the requested unit.
    func weeklyAverage(in unit: GlucoseUnit) -> Double? {
        let list = weeklyReadings()
        guard !list.isEmpty else { return nil }
        let total = list.reduce(0.0) { $0 + $1.value(in: unit) }
        return total / Double(list.count)
    }

    var latest: GlucoseReading? {
        readings.first
    }
}
