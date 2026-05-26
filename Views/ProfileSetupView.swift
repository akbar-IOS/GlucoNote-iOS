//
//  ProfileSetupView.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI
import UIKit

struct ProfileSetupView: View {
    @StateObject private var viewModel: ProfileSetupViewModel
    @State private var showPhotoPicker = false

    init(profileStore: UserProfileStore) {
        _viewModel = StateObject(wrappedValue: ProfileSetupViewModel(profileStore: profileStore))
    }

    var body: some View {
        ZStack {
            Color(.systemBlue)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        headerSection
                        formCard
                        disclaimerCard
                        privacyNote
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 40)
                    .padding(.bottom, 24)
                }

                getStartedButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)
            }
        }
        .alert("Invalid Data", isPresented: $viewModel.showingAlert, actions: {
            Button("OK", role: .cancel) { }
        }, message: {
            Text(viewModel.alertMessage)
        })
        .sheet(isPresented: $showPhotoPicker) {
            PhotoPicker(imageData: $viewModel.photoData)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("Welcome to GlucoNote")
                .font(.system(size: 28, weight: .bold))
                .multilineTextAlignment(.center)
                .foregroundColor(.white)

            Text("Set up your profile to start tracking glucose easily.")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.white.opacity(0.85))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Form

    private var formCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            photoSection
            nameFields
            ageField
            Divider().padding(.vertical, 4)
            unitAndRangeFields
            reminderToggle
        }
        .padding(20)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.1), radius: 16, x: 0, y: 8)
    }

    private var photoSection: some View {
        VStack(spacing: 12) {
            ZStack {
                if let data = viewModel.photoData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 96, height: 96)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color(UIColor.tertiarySystemFill))
                        .frame(width: 96, height: 96)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.largeTitle)
                                .foregroundColor(.secondary)
                        )
                }
                Circle()
                    .stroke(Color(UIColor.separator), lineWidth: 1)
                    .frame(width: 96, height: 96)
            }

            Button(viewModel.photoData == nil ? "Add Photo (optional)" : "Change Photo") {
                showPhotoPicker = true
            }
            .buttonStyle(.bordered)

            if viewModel.photoData != nil {
                Button("Remove Photo", role: .destructive) {
                    viewModel.removePhoto()
                }
                .font(.caption)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var nameFields: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("First Name").labelStyle()
                roundedField(placeholder: "Enter your first name",
                             text: $viewModel.firstName,
                             keyboard: .default,
                             autocapitalization: .words)
                if viewModel.didAttemptSubmit && !viewModel.isFirstNameValid {
                    errorText("First name cannot be empty.")
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Last Name").labelStyle()
                roundedField(placeholder: "Enter your last name",
                             text: $viewModel.lastName,
                             keyboard: .default,
                             autocapitalization: .words)
                if viewModel.didAttemptSubmit && !viewModel.isLastNameValid {
                    errorText("Last name cannot be empty.")
                }
            }
        }
    }

    private var ageField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Age").labelStyle()
            roundedField(placeholder: "Enter your age",
                         text: $viewModel.ageText,
                         keyboard: .numberPad)
            .onChange(of: viewModel.ageText) { _, _ in viewModel.sanitizeAge() }

            if let error = viewModel.ageError {
                errorText(error)
            }
        }
    }

    private var unitAndRangeFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Glucose Unit").labelStyle()
                Picker("", selection: $viewModel.selectedUnit) {
                    ForEach(GlucoseUnit.allCases) { unit in
                        Text(unit.displayName).tag(unit)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: viewModel.selectedUnit) { oldValue, newValue in
                    viewModel.convertRange(from: oldValue, to: newValue)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Target Range").labelStyle()
                HStack(spacing: 12) {
                    roundedField(placeholder: "Min",
                                 text: $viewModel.targetMinText,
                                 keyboard: .numberPad)
                    .onChange(of: viewModel.targetMinText) { _, _ in viewModel.sanitizeTargetMin() }
                    roundedField(placeholder: "Max",
                                 text: $viewModel.targetMaxText,
                                 keyboard: .numberPad)
                    .onChange(of: viewModel.targetMaxText) { _, _ in viewModel.sanitizeTargetMax() }
                }
                if let error = viewModel.rangeError {
                    errorText(error)
                }
            }
        }
    }

    private var reminderToggle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Toggle(isOn: $viewModel.reminderEnabled) {
                Text("Daily Reminder")
                    .font(.subheadline.weight(.semibold))
            }
            Text("Receive a reminder at 9:00 AM to check your glucose. You can change the time later.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Disclaimer

    private var disclaimerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            MedicalDisclaimerView(style: .full)
            Toggle(isOn: $viewModel.disclaimerAcknowledged) {
                Text("I understand this app is not a medical device.")
                    .font(.subheadline.weight(.medium))
            }
        }
        .padding(20)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.1), radius: 16, x: 0, y: 8)
    }

    private var privacyNote: some View {
        Text("Your data stays on your device.")
            .font(.footnote)
            .foregroundColor(Color.white.opacity(0.85))
            .multilineTextAlignment(.center)
            .padding(.top, 8)
    }

    // MARK: - Submit

    private var getStartedButton: some View {
        Button {
            _ = viewModel.submit()
        } label: {
            HStack(spacing: 0) {
                Text("Get started")
                    .font(.headline)
                    .foregroundColor(.black)
                    .padding(.leading, 24)

                Spacer()

                ZStack {
                    RoundedRectangle(cornerRadius: 999)
                        .fill(Color.black)
                    Text("→")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                .frame(width: 52, height: 48)
                .padding(4)
            }
            .frame(height: 60)
            .background(Color.white)
            .cornerRadius(999)
        }
        .disabled(!viewModel.isFormValid)
        .opacity(viewModel.isFormValid ? 1.0 : 0.5)
    }

    // MARK: - Helpers

    private func roundedField(
        placeholder: String,
        text: Binding<String>,
        keyboard: UIKeyboardType,
        autocapitalization: TextInputAutocapitalization? = nil
    ) -> some View {
        TextField(placeholder, text: text)
            .padding(.horizontal, 14)
            .frame(height: 50)
            .background(Color(UIColor.tertiarySystemBackground))
            .cornerRadius(12)
            .keyboardType(keyboard)
            .textInputAutocapitalization(autocapitalization ?? .none)
    }

    private func errorText(_ message: String) -> some View {
        Text(message)
            .font(.caption)
            .foregroundColor(.red)
    }
}

private extension Text {
    func labelStyle() -> some View {
        self.font(.subheadline.weight(.semibold))
            .foregroundColor(.secondary)
    }
}

#Preview {
    ProfileSetupView(profileStore: UserProfileStore())
}
