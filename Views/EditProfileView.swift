//
//  EditProfileView.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI
import UIKit

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: EditProfileViewModel
    @State private var showPhotoPicker = false

    init(profile: UserProfile, profileStore: UserProfileStore) {
        _viewModel = StateObject(
            wrappedValue: EditProfileViewModel(profile: profile, profileStore: profileStore)
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                profilePhotoSection
                nameSection
                unitSection
                rangeSection
                reminderSection
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        Task {
                            if await viewModel.save() {
                                // Only auto-dismiss when there is no follow-up alert.
                                if !viewModel.notificationDeniedAlert {
                                    dismiss()
                                }
                            }
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showPhotoPicker) {
                PhotoPicker(imageData: $viewModel.photoData)
            }
            .alert("Invalid fields", isPresented: $viewModel.showErrorAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Please fix name and target range before saving.")
            }
            .alert("Notifications Disabled", isPresented: $viewModel.notificationDeniedAlert) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                    dismiss()
                }
                Button("Not Now", role: .cancel) {
                    dismiss()
                }
            } message: {
                Text("Notifications are disabled for GlucoNote. To receive reminders, enable them in Settings.")
            }
        }
    }

    // MARK: - Sections

    private var profilePhotoSection: some View {
        Section {
            VStack(spacing: 16) {
                photoView
                Button(viewModel.photoData == nil ? "Add Photo" : "Change Photo") {
                    showPhotoPicker = true
                }
                .buttonStyle(.bordered)

                if viewModel.photoData != nil {
                    Button("Remove Photo", role: .destructive) {
                        viewModel.removePhoto()
                    }
                }
            }
            .listRowInsets(EdgeInsets(top: 16, leading: 0, bottom: 16, trailing: 0))
            .listRowBackground(Color.clear)
        }
    }

    private var photoView: some View {
        ZStack {
            if let data = viewModel.photoData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color(UIColor.tertiarySystemFill))
                    .frame(width: 120, height: 120)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                    )
            }
            Circle()
                .stroke(Color(UIColor.separator), lineWidth: 1)
                .frame(width: 120, height: 120)
        }
        .frame(maxWidth: .infinity)
    }

    private var nameSection: some View {
        Section("Name") {
            TextField("First Name", text: $viewModel.firstName)
                .textInputAutocapitalization(.words)
                .onChange(of: viewModel.firstName) { _, _ in viewModel.clearFirstNameError() }
            if let msg = viewModel.firstNameError {
                errorText(msg)
            }
            TextField("Last Name", text: $viewModel.lastName)
                .textInputAutocapitalization(.words)
                .onChange(of: viewModel.lastName) { _, _ in viewModel.clearLastNameError() }
            if let msg = viewModel.lastNameError {
                errorText(msg)
            }
        }
    }

    private var unitSection: some View {
        Section("Glucose Unit") {
            Picker("Unit", selection: $viewModel.selectedUnit) {
                ForEach(GlucoseUnit.allCases) { unit in
                    Text(unit.displayName).tag(unit)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: viewModel.selectedUnit) { oldValue, newValue in
                viewModel.convertRange(from: oldValue, to: newValue)
            }
        }
    }

    private var rangeSection: some View {
        Section("Target Range") {
            HStack {
                TextField("Min", text: $viewModel.targetMinText)
                    .keyboardType(.numberPad)
                    .onChange(of: viewModel.targetMinText) { _, _ in viewModel.sanitizeTargetMin() }
                TextField("Max", text: $viewModel.targetMaxText)
                    .keyboardType(.numberPad)
                    .onChange(of: viewModel.targetMaxText) { _, _ in viewModel.sanitizeTargetMax() }
            }
            if let msg = viewModel.rangeError {
                errorText(msg)
            }
        }
    }

    private var reminderSection: some View {
        Section {
            Toggle("Daily Reminder", isOn: $viewModel.reminderEnabled)
            if viewModel.reminderEnabled {
                DatePicker(
                    "Reminder time",
                    selection: $viewModel.reminderTime,
                    displayedComponents: .hourAndMinute
                )
            }
        } footer: {
            Text("Receive a daily reminder to check your glucose.")
        }
    }

    private func errorText(_ message: String) -> some View {
        Text(message)
            .font(.caption)
            .foregroundColor(.red)
    }
}

#Preview {
    EditProfileView(
        profile: UserProfile(
            firstName: "Jane",
            lastName: "Doe",
            age: 30,
            unit: .mgdl,
            targetMin: 70,
            targetMax: 180,
            reminderEnabled: false,
            profilePhotoData: nil
        ),
        profileStore: UserProfileStore()
    )
}
