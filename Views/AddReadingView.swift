//
//  AddReadingView.swift
//  GlucoNote
//
//  Created by Akbar Abdullo on 2/25/26.
//

import SwiftUI

struct AddReadingView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: AddReadingViewModel

    init(unit: GlucoseUnit, glucoseStore: GlucoseStore) {
        _viewModel = StateObject(
            wrappedValue: AddReadingViewModel(unit: unit, glucoseStore: glucoseStore)
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Glucose value") {
                    HStack {
                        TextField("Value", text: $viewModel.valueText)
                            .keyboardType(.decimalPad)
                            .accessibilityLabel("Glucose value in \(viewModel.unit.displayName)")
                        Text(viewModel.unit.displayName)
                            .foregroundColor(.secondary)
                    }
                    if let message = viewModel.errorMessage {
                        Text(message)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }

                Section("Date & time") {
                    DatePicker(
                        "When",
                        selection: $viewModel.readingDate,
                        in: ...viewModel.maxDate,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }
            }
            .navigationTitle("Add Reading")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if viewModel.save() { dismiss() }
                    }
                    .fontWeight(.semibold)
                    .disabled(!viewModel.isValid)
                }
            }
        }
    }
}

#Preview {
    AddReadingView(unit: .mgdl, glucoseStore: GlucoseStore())
}
