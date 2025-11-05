// MARK: - LogEntryRowView.swift

import SwiftUI
import RealmSwift

struct LogEntryRowView: View {
    
    let entry: LogEntry
    
    private var icon: (name: String, color: Color) {
        switch entry.type {
        case .food:
            return ("fork.knife", .accentColor)
        case .water:
            return ("drop.fill", .blue)
        case .activity:
            return ("figure.walk", .orange)
        }
    }
    
    private var title: String {
        switch entry.type {
        case .food:
            return "Food"
        case .water:
            return "Water"
        case .activity:
            return "Activity"
        }
    }
    
    private var formattedAmount: String {
        switch entry.type {
        case .food:
            return "\(Int(entry.amount)) g"
        case .water:
            return "\(Int(entry.amount)) ml"
        case .activity:
            return "\(Int(entry.amount)) min"
        }
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: entry.date)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon.name)
                .font(.title2)
                .foregroundColor(icon.color)
                .frame(width: 30)
            
            VStack(alignment: .leading) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primaryText)
                Text(formattedTime)
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            Text(formattedAmount)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primaryText)
        }
        .padding()
        .background(Color.elementBackground)
        .cornerRadius(12)
    }
}
