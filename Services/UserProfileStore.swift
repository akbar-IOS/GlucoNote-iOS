//
//  UserProfileStore.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation
import Combine

@MainActor
final class UserProfileStore: ObservableObject {
    @Published private(set) var profile: UserProfile?
    @Published private(set) var hasCompletedSetup: Bool

    private let repository: UserProfileRepository

    convenience init() {
        self.init(repository: UserDefaultsProfileRepository())
    }

    init(repository: UserProfileRepository) {
        self.repository = repository
        self.profile = repository.load()
        self.hasCompletedSetup = repository.hasCompletedSetup()
    }

    func save(_ profile: UserProfile) {
        repository.save(profile)
        self.profile = profile
        self.hasCompletedSetup = true
    }

    func deleteAll() {
        repository.deleteAll()
        profile = nil
        hasCompletedSetup = false
    }
}
