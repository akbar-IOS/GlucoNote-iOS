//
//  HomeView.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject private var glucoseStore: GlucoseStore
    @EnvironmentObject private var profileStore: UserProfileStore

    @State private var showAddReading = false
    @State private var showFullHistory = false
    @State private var showEditProfile = false
    @State private var showDayHistory = false
    @State private var showSettings = false
    @State private var selectedDate: Date = Date()

    private var viewModel: HomeViewModel {
        HomeViewModel(glucoseStore: glucoseStore, profileStore: profileStore)
    }

    private var cardBackground: Color {
        Color(UIColor.secondarySystemGroupedBackground)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    profileSection
                    if viewModel.isHighRisk { riskBanner }
                    todaysGlucoseCard
                    addGlucoseButton
                    historySection
                    if viewModel.hasReadings, viewModel.weeklyAverage != nil {
                        weeklyAverageCard
                    }
                    MedicalDisclaimerView(style: .compact)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showEditProfile = true
                    } label: {
                        Image(systemName: "pencil")
                    }
                    .accessibilityLabel("Edit profile")
                }
            }
            .sheet(isPresented: $showAddReading) {
                if let unit = viewModel.profile?.unit {
                    AddReadingView(unit: unit, glucoseStore: glucoseStore)
                }
            }
            .sheet(isPresented: $showFullHistory) {
                FullHistoryView()
            }
            .sheet(isPresented: $showDayHistory) {
                DayHistoryView(date: selectedDate)
            }
            .sheet(isPresented: $showEditProfile) {
                if let profile = viewModel.profile {
                    EditProfileView(profile: profile, profileStore: profileStore)
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(glucoseStore: glucoseStore, profileStore: profileStore)
            }
            .onAppear { viewModel.refreshReminderIfNeeded() }
        }
    }

    // MARK: - Profile section

    private var profileSection: some View {
        HStack(spacing: 16) {
            profileImage
            VStack(alignment: .leading, spacing: 4) {
                if let profile = viewModel.profile {
                    Text(viewModel.greetingTitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(profile.fullName)
                        .font(.title2.bold())
                        .foregroundColor(.primary)
                }
                Text("Today's Overview")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 8)
    }

    private var profileImage: some View {
        ZStack {
            if let data = viewModel.profile?.profilePhotoData,
               let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color(UIColor.tertiarySystemFill))
                    .frame(width: 64, height: 64)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    )
            }
            Circle()
                .stroke(Color(UIColor.systemBackground), lineWidth: 2)
                .frame(width: 64, height: 64)
        }
        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
        .accessibilityHidden(true)
    }

    // MARK: - Risk banner

    private var riskBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.white)
            Text("High glucose detected. Consider checking again.")
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white)
            Spacer()
        }
        .padding(14)
        .background(Color.red)
        .cornerRadius(12)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Today's glucose card

    private var todaysGlucoseCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Today's Glucose")
                .font(.headline)
                .foregroundColor(.secondary)

            if let display = viewModel.latestDisplayValue,
               let status = viewModel.latestStatus,
               let reading = viewModel.latestReading {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Circle()
                        .fill(status.color)
                        .frame(width: 14, height: 14)
                        .accessibilityHidden(true)
                    Text(String(format: display.unit.formatString, display.value))
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(status.color)
                    Text(display.unit.displayName)
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
                .padding(12)
                .background(status.color.opacity(0.08))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(status.color.opacity(0.3), lineWidth: 1)
                )
                .accessibilityElement(children: .combine)
                .accessibilityLabel(
                    "Latest reading: \(String(format: display.unit.formatString, display.value)) \(display.unit.displayName)"
                )

                Text("Last updated at \(reading.date.shortTimeString)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                emptyTodayCard
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    private var emptyTodayCard: some View {
        VStack(spacing: 16) {
            Text("No readings yet")
                .font(.title2.bold())
                .foregroundColor(.primary)
            Text("Add your first glucose reading to start.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button {
                showAddReading = true
            } label: {
                Text("Add First Glucose")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.accentColor)
                    .cornerRadius(12)
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Add glucose button

    private var addGlucoseButton: some View {
        Button {
            showAddReading = true
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Add Glucose Reading")
                    .font(.headline)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(Color.accentColor)
            .cornerRadius(16)
            .shadow(color: Color.accentColor.opacity(0.35), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add glucose reading")
    }

    // MARK: - History strip

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("History")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                Button("See all") {
                    showFullHistory = true
                }
                .font(.subheadline.weight(.medium))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.lastSevenDays, id: \.self) { date in
                        dayCircleButton(for: date)
                    }
                }
                .padding(.vertical, 8)
            }
        }
    }

    private func dayCircleButton(for date: Date) -> some View {
        let calendar = Calendar.current
        let isToday = calendar.isDateInToday(date)
        let hasReading = viewModel.hasReading(on: date)

        return Button {
            selectedDate = date
            showDayHistory = true
        } label: {
            VStack(spacing: 6) {
                Text(viewModel.dayLabel(for: date))
                    .font(.caption)
                    .foregroundColor(.secondary)
                ZStack {
                    Circle()
                        .fill(Color(UIColor.tertiarySystemFill))
                        .frame(width: 44, height: 44)
                    Text("\(calendar.component(.day, from: date))")
                        .font(.subheadline.weight(isToday ? .bold : .regular))
                        .foregroundColor(.primary)
                }
                if hasReading {
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 8, height: 8)
                }
            }
            .frame(width: 56)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            "\(viewModel.dayLabel(for: date)), \(hasReading ? "has readings" : "no readings")"
        )
    }

    // MARK: - Weekly average

    private var weeklyAverageCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Weekly Average")
                .font(.headline)
                .foregroundColor(.secondary)
            if let avg = viewModel.weeklyAverage, let profile = viewModel.profile {
                Text(String(format: "Average: \(profile.unit.formatString) %@", avg, profile.unit.displayName))
                    .font(.title2.bold())
                    .foregroundColor(.primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(cardBackground)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }
}

#Preview {
    HomeView()
        .environmentObject(GlucoseStore())
        .environmentObject(UserProfileStore())
}
