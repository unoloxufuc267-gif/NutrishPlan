// MARK: - InfoCardView.swift

import SwiftUI

struct InfoCardView: View {
    let title: String
    let content: String
    let emoji: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(emoji)
                    .font(.title)
                Text(title)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.primaryText)
            }
            Text(content)
                .font(.body)
                .foregroundColor(.secondaryText)
                .lineSpacing(5)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.elementBackground)
        .cornerRadius(16)
    }
}
