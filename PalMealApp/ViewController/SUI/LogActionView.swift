// MARK: - LogActionView.swift

import SwiftUI

enum LogActionType {
    case food, water, activity
    
    var title: String {
        switch self {
        case .food: return "Log Food"
        case .water: return "Log Water"
        case .activity: return "Log Activity"
        }
    }
    
    var unit: String {
        switch self {
        case .food: return "grams"
        case .water: return "ml"
        case .activity: return "minutes"
        }
    }
}

struct LogActionView: View {
    let type: LogActionType
    @Binding var amount: String
    let onSave: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Enter Amount")) {
                    HStack {
                        TextField("Amount", text: $amount)
                            .keyboardType(.numberPad)
                        Text(type.unit)
                            .foregroundColor(.secondaryText)
                    }
                }
            }
            .navigationTitle(type.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                    .disabled(amount.isEmpty)
                }
            }
        }
        .tint(.accentColor)
    }
}
