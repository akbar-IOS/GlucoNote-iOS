//
//  GlucoseRepository.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation

protocol GlucoseRepository {
    func loadAll() -> [GlucoseReading]
    func saveAll(_ readings: [GlucoseReading])
    func deleteAll()
}

struct UserDefaultsGlucoseRepository: GlucoseRepository {
    private let key = "glucoseReadings"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadAll() -> [GlucoseReading] {
        guard let data = defaults.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([GlucoseReading].self, from: data)) ?? []
    }

    func saveAll(_ readings: [GlucoseReading]) {
        guard let data = try? JSONEncoder().encode(readings) else { return }
        defaults.set(data, forKey: key)
    }

    func deleteAll() {
        defaults.removeObject(forKey: key)
    }
}
