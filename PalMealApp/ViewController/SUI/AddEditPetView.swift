// MARK: - AddEditPetView.swift

import SwiftUI
import RealmSwift

@MainActor
class AddEditPetViewModel: ObservableObject {
    enum Mode {
        case add
        case edit(Pet)
    }
    
    let mode: Mode
    private var petId: UUID?
    
    @Published var name: String = ""
    @Published var type: PetType = .dog
    @Published var breed: String = ""
    @Published var birthday: Date = Date()
    @Published var weight: String = ""
    @Published var activityLevel: ActivityLevel = .medium
    @Published var imageData: Data?
    
    @Published var allergies: String = ""
    @Published var favoriteFoods: String = ""
    @Published var notes: String = ""
    
    var navigationTitle: String {
        switch mode {
        case .add: return "New Pet"
        case .edit: return "Edit Pet"
        }
    }
    
    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !breed.trimmingCharacters(in: .whitespaces).isEmpty &&
        !weight.trimmingCharacters(in: .whitespaces).isEmpty &&
        Double(weight) != nil
    }
    
    init(mode: Mode) {
        self.mode = mode
        if case .edit(let pet) = mode {
            self.petId = pet.id
            self.name = pet.name
            self.type = pet.type
            self.breed = pet.breed
            self.birthday = pet.birthday
            self.weight = String(pet.weight)
            self.activityLevel = pet.activityLevel
            self.imageData = pet.imageData
            self.allergies = pet.allergies ?? ""
            self.favoriteFoods = pet.favoriteFoods ?? ""
            self.notes = pet.notes ?? ""
        }
    }
    
    func save() {
        guard isFormValid, let weightDouble = Double(weight) else { return }
        
        do {
            try PersistenceService.shared.savePet(
                id: petId,
                name: name,
                breed: breed,
                birthday: birthday,
                weight: weightDouble,
                type: type,
                activityLevel: activityLevel,
                imageData: imageData,
                allergies: allergies.isEmpty ? nil : allergies,
                favoriteFoods: favoriteFoods.isEmpty ? nil : favoriteFoods,
                notes: notes.isEmpty ? nil : notes
            )
            
            if imageData != nil {
                GamificationService.shared.unlockAchievement(withId: "add_photo")
            }
            
        } catch {
            print("Failed to save pet: \(error)")
        }
    }
}

struct AddEditPetView: View {
    @StateObject private var viewModel: AddEditPetViewModel
    @Environment(\.dismiss) private var dismiss
    
    var onSave: () -> Void
    
    init(mode: AddEditPetViewModel.Mode, onSave: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: AddEditPetViewModel(mode: mode))
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    HStack {
                        Spacer()
                        ImagePicker(imageData: $viewModel.imageData)
                        Spacer()
                    }
                    .padding(.vertical)
                }
                
                Section(header: Text("General Info")) {
                    TextField("Name", text: $viewModel.name)
                    Picker("Type", selection: $viewModel.type) {
                        ForEach(PetType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    TextField("Breed", text: $viewModel.breed)
                }
                
                Section(header: Text("Details")) {
                    DatePicker("Birthday", selection: $viewModel.birthday, in: ...Date(), displayedComponents: .date)
                    TextField("Weight (kg)", text: $viewModel.weight)
                        .keyboardType(.decimalPad)
                    Picker("Activity Level", selection: $viewModel.activityLevel) {
                        ForEach(ActivityLevel.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                }
                
                Section(header: Text("Additional Info (Optional)")) {
                    TextField("Allergies (comma separated)", text: $viewModel.allergies)
                    TextField("Favorite Foods", text: $viewModel.favoriteFoods)
                    VStack(alignment: .leading) {
                        Text("Notes").font(.caption).foregroundColor(.secondaryText)
                        TextEditor(text: $viewModel.notes)
                            .frame(height: 100)
                    }
                }
            }
            .navigationTitle(viewModel.navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        viewModel.save()
                        onSave()
                        dismiss()
                    }
                    .disabled(!viewModel.isFormValid)
                }
            }
            .tint(Color.accentColor)
        }
    }
}
