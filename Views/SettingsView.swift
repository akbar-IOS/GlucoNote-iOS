//
//  SettingsView.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: SettingsViewModel

    init(glucoseStore: GlucoseStore, profileStore: UserProfileStore) {
        _viewModel = StateObject(
            wrappedValue: SettingsViewModel(
                glucoseStore: glucoseStore,
                profileStore: profileStore
            )
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("About") {
                    LabeledContent("App", value: "GlucoNote")
                    LabeledContent("Version", value: viewModel.appVersion)
                }

                Section("Medical Disclaimer") {
                    MedicalDisclaimerView(style: .full)
                        .padding(.vertical, 4)
                }

                Section("Privacy") {
                    Text("Your profile, photo, and glucose readings are stored only on this device. GlucoNote does not use accounts, analytics, tracking, or servers to collect your information.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Section {
                    Button(role: .destructive) {
                        viewModel.showDeleteConfirmation = true
                    } label: {
                        Label("Delete All Data", systemImage: "trash")
                    }
                } footer: {
                    Text("Removes your profile and all glucose readings from this device. This cannot be undone.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .confirmationDialog(
                "Delete all data?",
                isPresented: $viewModel.showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete Everything", role: .destructive) {
                    viewModel.deleteAllData()
                    dismiss()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will remove your profile and all readings. You cannot undo this.")
            }
        }
    }
}

#Preview {
    SettingsView(
        glucoseStore: GlucoseStore(),
        profileStore: UserProfileStore()
    )
}
