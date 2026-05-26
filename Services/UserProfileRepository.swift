//
//  UserProfileRepository.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation

protocol UserProfileRepository {
    func load() -> UserProfile?
    func save(_ profile: UserProfile)
    func hasCompletedSetup() -> Bool
    func deleteAll()
}

struct UserDefaultsProfileRepository: UserProfileRepository {
    private let profileKey = "userProfile"
    private let setupKey = "hasCompletedProfileSetup"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> UserProfile? {
        guard let data = defaults.data(forKey: profileKey) else { return nil }
        return try? JSONDecoder().decode(UserProfile.self, from: data)
    }

    func save(_ profile: UserProfile) {
        guard let data = try? JSONEncoder().encode(profile) else { return }
        defaults.set(data, forKey: profileKey)
        defaults.set(true, forKey: setupKey)
    }

    func hasCompletedSetup() -> Bool {
        defaults.bool(forKey: setupKey)
    }

    func deleteAll() {
        defaults.removeObject(forKey: profileKey)
        defaults.removeObject(forKey: setupKey)
    }
}
