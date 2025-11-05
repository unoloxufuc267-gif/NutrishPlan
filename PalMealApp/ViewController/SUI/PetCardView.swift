// MARK: - PetCardView.swift

import SwiftUI
import RealmSwift

struct PetCardView: View {
    let pet: Pet
    
    var body: some View {
        HStack(spacing: 16) {
            if let imageData = pet.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
            } else {
                Image(systemName: pet.type == .dog ? "dog.fill" : "cat.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .padding(20)
                    .background(Color.secondaryAccentColor)
                    .foregroundColor(.white)
                    .clipShape(Circle())
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(pet.name)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.primaryText)
                Text(pet.breed)
                    .font(.headline)
                    .foregroundColor(.secondaryText)
            }
            Spacer()
        }
        .padding()
        .background(Color.elementBackground)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}
