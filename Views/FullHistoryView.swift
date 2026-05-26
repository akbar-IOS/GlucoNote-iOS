//
//  FullHistoryView.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI

struct FullHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var glucoseStore: GlucoseStore

    @State private var pendingDeleteID: UUID?

    private var sections: [(date: Date, readings: [GlucoseReading])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: glucoseStore.readings) {
            calendar.startOfDay(for: $0.date)
        }
        return grouped
            .map { (date: $0.key, readings: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            Group {
                if glucoseStore.readings.isEmpty {
                    Text("No readings yet.")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(sections, id: \.date) { section in
                            Section(section.date.longDateString) {
                                ForEach(section.readings) { reading in
                                    readingRow(reading)
                                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                            Button(role: .destructive) {
                                                pendingDeleteID = reading.id
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .confirmationDialog(
                "Delete this reading?",
                isPresented: Binding(
                    get: { pendingDeleteID != nil },
                    set: { if !$0 { pendingDeleteID = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let id = pendingDeleteID {
                        glucoseStore.delete(id: id)
                    }
                    pendingDeleteID = nil
                }
                Button("Cancel", role: .cancel) {
                    pendingDeleteID = nil
                }
            }
        }
    }

    private func readingRow(_ reading: GlucoseReading) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(String(format: "\(reading.unit.formatString) %@", reading.value, reading.unit.displayName))
                .font(.title3.bold())
            Text(reading.date.shortTimeString)
                .font(.caption)
                .foregroundColor(.secondary)
            if let note = reading.note, !note.isEmpty {
                Text(note)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
    }
}
