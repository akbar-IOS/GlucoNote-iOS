//
//  MedicalDisclaimerView.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI

/// Reusable medical disclaimer text used on onboarding and in Settings.
struct MedicalDisclaimerView: View {
    let style: Style

    enum Style {
        case compact
        case full
    }

    var body: some View {
        switch style {
        case .compact:
            Text(Self.compactText)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
        case .full:
            VStack(alignment: .leading, spacing: 12) {
                Text("Medical Disclaimer")
                    .font(.headline)
                Text(Self.fullText)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }

    static let compactText =
        "GlucoNote is not a medical device. Readings are for personal tracking only. Always consult a healthcare professional for medical advice."

    static let fullText = """
GlucoNote is intended for personal tracking only. It is not a medical device and \
is not intended to diagnose, treat, cure, or prevent any disease.

Readings entered in this app are self-reported and may be inaccurate. Do not rely \
on this app for clinical decisions. Always consult a qualified healthcare \
professional regarding your blood glucose levels, medication, or treatment plan.

In an emergency, contact local emergency services immediately.
"""
}
