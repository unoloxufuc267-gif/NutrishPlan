// MARK: - PetDetailView.swift

import SwiftUI
import RealmSwift

@MainActor
class PetDetailViewModel: ObservableObject {
    @ObservedRealmObject var pet: Pet
    
    @Published var isLoading: Bool = false
    @Published var planResponse: AIPlanResponse?
    
    @Published var showingErrorAlert = false
    @Published var errorMessage: String = ""
    
    
    init(pet: Pet) {
        self.pet = pet
        loadPlanFromStorage()
    }
    
    func loadPlanFromStorage() {
        if let jsonString = pet.mealPlanJSON,
           let jsonData = jsonString.data(using: .utf8) {
            self.planResponse = try? JSONDecoder().decode(AIPlanResponse.self, from: jsonData)
        }
    }
    
    func generatePlan() async {
        isLoading = true
        
        let petId = pet.id
        let petType = pet.type
        let breed = pet.breed
        let age = pet.ageString
        let weight = pet.weight
        let activityLevel = pet.activityLevel
        let allergies = pet.allergies
        let favoriteFoods = pet.favoriteFoods
        
        do {
            let response = try await GeminiService.shared.generateMealPlan(
                petType: petType,
                breed: breed,
                age: age,
                weight: weight,
                activityLevel: activityLevel,
                allergies: allergies,
                favoriteFoods: favoriteFoods
            )
            
            try PersistenceService.shared.updateMealPlan(for: petId, response: response)
            
            // Reload from storage to ensure UI is in sync with the DB
            loadPlanFromStorage()
            
        } catch {
            errorMessage = "Failed to generate plan. Please try again later. \n\nDetails: \(error.localizedDescription)"
            showingErrorAlert = true
        }
        
        isLoading = false
    }
}


struct PetDetailView: View {
    @StateObject private var viewModel: PetDetailViewModel
    @State private var isShowingEditSheet = false
    
    init(pet: Pet) {
        _viewModel = StateObject(wrappedValue: PetDetailViewModel(pet: pet))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                petHeader
                mealPlanSection
            }
            .padding()
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle(viewModel.pet.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { // 👈 ADD THIS
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Edit") {
                            isShowingEditSheet = true
                        }
                    }
                }
                .sheet(isPresented: $isShowingEditSheet) { // 👈 ADD THIS
                    AddEditPetView(mode: .edit(viewModel.pet)) {
                        // Optional: refresh something if needed
                    }
                }
        .alert("Error", isPresented: $viewModel.showingErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage)
        }
    }
    
    private var petHeader: some View {
        HStack(spacing: 20) {
            if let imageData = viewModel.pet.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
            } else {
                Image(systemName: viewModel.pet.type == .dog ? "dog.fill" : "cat.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .padding(25)
                    .background(Color.secondaryAccentColor)
                    .foregroundColor(.white)
                    .clipShape(Circle())
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.pet.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text(viewModel.pet.breed)
                    .font(.headline)
                    .foregroundColor(.secondaryText)
                Text("\(viewModel.pet.ageString) • \(String(format: "%.1f", viewModel.pet.weight)) kg")
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            }
            Spacer()
        }
    }
    
    private var mealPlanSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("AI Meal Plan")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primaryText)
                Spacer()
                Button(action: {
                    Task { await viewModel.generatePlan() }
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .font(.headline)
                    }
                }
                .disabled(viewModel.isLoading)
                .tint(Color.accentColor)
            }
            
            if let plan = viewModel.planResponse {
                VStack(spacing: 16) {
                    ForEach(plan.schedule, id: \.name) { meal in
                        MealCardView(mealName: meal.name, time: meal.time, portion: meal.portionInGrams)
                    }
                    InfoCardView(title: plan.recommendedDiet.title, content: plan.recommendedDiet.content, emoji: plan.recommendedDiet.emoji)
                    InfoCardView(title: plan.recommendedFoods.title, content: plan.recommendedFoods.content, emoji: plan.recommendedFoods.emoji)
                    InfoCardView(title: plan.supplementsAndTreats.title, content: plan.supplementsAndTreats.content, emoji: plan.supplementsAndTreats.emoji)
                    
                    Text(plan.disclaimer)
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                }
            } else {
                generatePlanButton
            }
        }
    }
    
    private var generatePlanButton: some View {
        Button(action: {
            Task { await viewModel.generatePlan() }
        }) {
            Text("Generate Plan")
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.accentColor)
                .cornerRadius(12)
        }
        .disabled(viewModel.isLoading)
        .padding(.top)
    }
}
