// MARK: - SettingsRowView.swift

import SwiftUI

struct SettingsRowView: View {
    let iconName: String
    let title: String
    let tintColor: Color
    var content: String? = nil
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.headline)
                .foregroundColor(tintColor)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.primaryText)
            
            Spacer()
            
            if let content = content {
                Text(content)
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            } else {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .foregroundColor(.secondaryText)
            }
        }
    }
}
