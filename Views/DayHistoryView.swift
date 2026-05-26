//
//  DayHistoryView.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI

struct DayHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var glucoseStore: GlucoseStore

    let date: Date
    @State private var pendingDeleteID: UUID?

    private var readings: [GlucoseReading] {
        glucoseStore.readings(on: date)
    }

    var body: some View {
        NavigationStack {
            Group {
                if readings.isEmpty {
                    Text("No readings for this date.")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(readings) { reading in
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
            .navigationTitle(date.longDateString)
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
                .font(.title2.bold())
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
