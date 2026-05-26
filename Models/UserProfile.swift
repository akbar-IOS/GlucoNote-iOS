//
//  UserProfile.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import Foundation

struct UserProfile: Codable, Equatable {
    var firstName: String
    var lastName: String
    var age: Int
    var unit: GlucoseUnit
    var targetMin: Int
    var targetMax: Int
    var reminderEnabled: Bool
    var reminderHour: Int
    var reminderMinute: Int
    var profilePhotoData: Data?

    init(
        firstName: String,
        lastName: String,
        age: Int,
        unit: GlucoseUnit,
        targetMin: Int,
        targetMax: Int,
        reminderEnabled: Bool,
        reminderHour: Int = 9,
        reminderMinute: Int = 0,
        profilePhotoData: Data? = nil
    ) {
        self.firstName = firstName
        self.lastName = lastName
        self.age = age
        self.unit = unit
        self.targetMin = targetMin
        self.targetMax = targetMax
        self.reminderEnabled = reminderEnabled
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
        self.profilePhotoData = profilePhotoData
    }

    // Custom decoder so existing stored profiles (without reminder time fields) still load.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        firstName = try c.decode(String.self, forKey: .firstName)
        lastName = try c.decode(String.self, forKey: .lastName)
        age = try c.decode(Int.self, forKey: .age)
        unit = try c.decode(GlucoseUnit.self, forKey: .unit)
        targetMin = try c.decode(Int.self, forKey: .targetMin)
        targetMax = try c.decode(Int.self, forKey: .targetMax)
        reminderEnabled = try c.decode(Bool.self, forKey: .reminderEnabled)
        reminderHour = try c.decodeIfPresent(Int.self, forKey: .reminderHour) ?? 9
        reminderMinute = try c.decodeIfPresent(Int.self, forKey: .reminderMinute) ?? 0
        profilePhotoData = try c.decodeIfPresent(Data.self, forKey: .profilePhotoData)
    }

    var fullName: String {
        "\(firstName) \(lastName)"
    }
}
