// MARK: - CustomPetPicker.swift

import SwiftUI
import RealmSwift

struct CustomPetPicker: View {
    @ObservedResults(Pet.self, sortDescriptor: SortDescriptor(keyPath: "name", ascending: true)) var pets
    @Binding var selectedPet: Pet?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(pets) { pet in
                    PetChip(pet: pet, isSelected: pet.id == selectedPet?.id)
                        .onTapGesture {
                            selectedPet = pet
                        }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct PetChip: View {
    let pet: Pet
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            if let imageData = pet.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 30, height: 30)
                    .clipShape(Circle())
            } else {
                Image(systemName: pet.type == .dog ? "dog.fill" : "cat.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 15, height: 15)
                    .frame(width: 30, height: 30)
                    .background(Color.secondaryAccentColor)
                    .foregroundColor(.white)
                    .clipShape(Circle())
            }
            
            Text(pet.name)
                .font(.headline)
                .foregroundColor(isSelected ? .white : .primaryText)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? Color.accentColor : Color.elementBackground)
        .cornerRadius(20)
        .animation(.spring(), value: isSelected)
    }
}
