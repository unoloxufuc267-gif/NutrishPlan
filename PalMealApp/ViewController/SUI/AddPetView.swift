//// MARK: - AddPetView.swift
//
//import SwiftUI
//
//class AddPetViewModel: ObservableObject {
//    @Published var name: String = ""
//    @Published var type: PetType = .dog
//    @Published var breed: String = ""
//    @Published var birthday: Date = Date()
//    @Published var weight: String = ""
//    @Published var activityLevel: ActivityLevel = .medium
//    
//    var isFormValid: Bool {
//        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
//        !breed.trimmingCharacters(in: .whitespaces).isEmpty &&
//        !weight.trimmingCharacters(in: .whitespaces).isEmpty &&
//        Double(weight) != nil
//    }
//    
//    func savePet() {
//        do {
//            try PersistenceService.shared.savePet(from: self)
//        } catch {
//            print("Failed to save pet: \(error.localizedDescription)")
//        }
//    }
//}
//
//struct AddPetView: View {
//    
//    @StateObject private var viewModel = AddPetViewModel()
//    @Environment(\.dismiss) private var dismiss
//    
//    var onDismiss: () -> Void
//    
//    var body: some View {
//        NavigationView {
//            Form {
//                Section(header: Text("General Info")) {
//                    TextField("Name", text: $viewModel.name)
//                    
//                    Picker("Type", selection: $viewModel.type) {
//                        ForEach(PetType.allCases, id: \.self) { type in
//                            Text(type.rawValue).tag(type)
//                        }
//                    }
//                    
//                    TextField("Breed", text: $viewModel.breed)
//                }
//                
//                Section(header: Text("Details")) {
//                    DatePicker("Birthday", selection: $viewModel.birthday, displayedComponents: .date)
//                    
//                    TextField("Weight (kg)", text: $viewModel.weight)
//                        .keyboardType(.decimalPad)
//                    
//                    Picker("Activity Level", selection: $viewModel.activityLevel) {
//                        ForEach(ActivityLevel.allCases, id: \.self) { level in
//                            Text(level.displayName).tag(level)
//                        }
//                    }
//                }
//            }
//            .navigationTitle("New Pet")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button("Cancel") {
//                        dismiss()
//                    }
//                }
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button("Save") {
//                        viewModel.savePet()
//                        onDismiss()
//                    }
//                    .disabled(!viewModel.isFormValid)
//                }
//            }
//            .tint(Color.accentColor)
//        }
//    }
//}
