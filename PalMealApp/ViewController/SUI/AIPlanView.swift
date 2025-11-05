// MARK: - AIPlanView.swift

import SwiftUI
import RealmSwift

@MainActor
class AIPlanViewModel: ObservableObject {
    @ObservedResults(Pet.self, sortDescriptor: SortDescriptor(keyPath: "name", ascending: true)) var pets
    
    @Published var isShowingAddSheet = false
    @Published var petToEdit: Pet?
    
    // This UUID will force the view to redraw when needed
    @Published var viewId = UUID()
    
    func deletePet(_ pet: Pet) {
        do {
            try PersistenceService.shared.deletePet(pet)
            viewId = UUID() // Force refresh
        } catch {
            print("Failed to delete pet: \(error)")
        }
    }
    
    func refreshView() {
        viewId = UUID()
    }
}

struct AIPlanView: View {
    @State var uiid = UUID()
    @StateObject private var viewModel = AIPlanViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if viewModel.pets.isEmpty {
                    emptyStateView
                } else {
                    petListView
                }
            }
            .id(uiid)
            .navigationTitle("AI Plan")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.isShowingAddSheet = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.isShowingAddSheet) {
                AddEditPetView(mode: .add) {
                    viewModel.refreshView()
                }
                .onDisappear {
                    uiid = UUID()
                }
            }
            .sheet(item: $viewModel.petToEdit) { pet in
                AddEditPetView(mode: .edit(pet)) {
                    viewModel.refreshView()
                }
                .onDisappear {
                    uiid = UUID()
                }
            }
            .tint(Color.accentColor)
            .id(viewModel.viewId) // Force view redraw on UUID change
        }
        .onAppear {
            uiid = UUID()
        }
    }
    
    private var emptyStateView: some View {
           VStack(spacing: 20) {
               Image(systemName: "pawprint.circle")
                   .font(.system(size: 80))
                   .foregroundColor(.secondaryAccentColor)
               
               Text("No Pets Added Yet")
                   .font(.title2)
                   .fontWeight(.semibold)
                   .foregroundColor(.primaryText)
               
               Text("This is where your pets' profiles will live. Tap the '+' button to add your first companion and get a personalized meal plan.")
                   .font(.body)
                   .foregroundColor(.secondaryText)
                   .multilineTextAlignment(.center)
                   .padding(.horizontal, 40)
               
               Button(action: {
                   viewModel.isShowingAddSheet = true
               }) {
                   Text("Add Your First Pet")
                       .fontWeight(.semibold)
                       .foregroundColor(.white)
                       .padding()
                       .frame(maxWidth: .infinity)
                       .background(Color.accentColor)
                       .cornerRadius(12)
                       .padding(.horizontal, 40)
               }
               .padding(.top)
           }
       }
    private var petListView: some View {
        List {
            ForEach(viewModel.pets) { pet in
                NavigationLink(destination: PetDetailView(pet: pet)) {
                    petRow(for: pet)
                }
                .contextMenu {
                    Button {
                        viewModel.petToEdit = pet
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    
                    Button(role: .destructive) {
                        viewModel.deletePet(pet)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
    }
    
    private func petRow(for pet: Pet) -> some View {
        HStack(spacing: 16) {
            if let imageData = pet.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 60, height: 60)
                    .clipShape(Circle())
            } else {
                Image(systemName: pet.type == .dog ? "dog.fill" : "cat.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                    .padding(12)
                    .background(Color.secondaryAccentColor)
                    .foregroundColor(.white)
                    .clipShape(Circle())
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(pet.name)
                    .font(.headline)
                    .foregroundColor(.primaryText)
                Text(pet.breed)
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            }
            Spacer()
            Text(pet.ageString)
                .font(.callout)
                .foregroundColor(.secondaryText)
        }
        .padding(.vertical, 8)
    }
}
