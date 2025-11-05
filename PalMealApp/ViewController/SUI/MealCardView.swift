// MARK: - MealCardView.swift

import SwiftUI

struct MealCardView: View {
    let mealName: String
    let time: String
    let portion: Int
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(mealName)
                    .font(.headline)
                    .foregroundColor(.primaryText)
                Text("at \(time)")
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            Text("\(portion) g")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.accentColor)
        }
        .padding()
        .background(Color.elementBackground)
        .cornerRadius(16)
    }
}
