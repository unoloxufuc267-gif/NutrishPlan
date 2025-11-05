//// MARK: - HomeView.swift
//
//import SwiftUI
//import RealmSwift
//
//@MainActor
//class HomeViewModel: ObservableObject {
//    @ObservedResults(Pet.self, sortDescriptor: SortDescriptor(keyPath: "name", ascending: true)) var pets
//    @Published var selectedPet: Pet?
//    @Published var selectedPetIndex: Int = 0 {
//        didSet {
//            updateSelectedPet()
//        }
//    }
//    
//    @Published var foodProgress: Double = 0
//    @Published var waterProgress: Double = 0
//    @Published var activityProgress: Double = 0
//    
//    @Published var foodGoalText: String = "0g"
//    @Published var waterGoalText: String = "0ml"
//    
//    @Published var nextFeedingInfo: String = "No plan yet"
//    @Published var currentStreak: Int = 0
//    
//    @Published var showingLogSheet = false
//    @Published var logActionType: LogActionType = .food
//    @Published var logAmount: String = ""
//    
//    @Published var isShowingSettings = false
//    @Published var isShowingAddPetSheet = false // For empty state
//    
//    private var notificationToken: NotificationToken?
//    
//    init() {
//        updateSelectedPet()
//        updateStreak()
//        observePetChanges()
//    }
//    
//    private func updateSelectedPet() {
//        guard !pets.isEmpty, selectedPetIndex < pets.count else {
//            selectedPet = nil
//            updateDashboard()
//            return
//        }
//        selectedPet = pets[selectedPetIndex]
//        updateDashboard()
//    }
//    
//    func updateDashboard() {
//        guard let pet = selectedPet else {
//            foodProgress = 0
//            waterProgress = 0
//            activityProgress = 0
//            foodGoalText = "0g"
//            waterGoalText = "0ml"
//            nextFeedingInfo = "No plan yet"
//            return
//        }
//        
//        guard let todayLogs = PersistenceService.shared.fetchLogEntries(for: pet.id, on: Date()) else {
//            foodProgress = 0
//            waterProgress = 0
//            activityProgress = 0
//            return
//        }
//        
//        let totalFoodGoal = pet.feedingSchedules.reduce(0) { $0 + $1.portionInGrams }
//        let foodLogged = todayLogs.filter { $0.type == .food }.reduce(0.0) { $0 + $1.amount }
//        foodProgress = totalFoodGoal > 0 ? (foodLogged / Double(totalFoodGoal)) : 0
//        foodGoalText = "\(Int(foodLogged)) / \(totalFoodGoal)g"
//        
//        let waterGoal = pet.dailyWaterGoal ?? 1000
//        let waterLogged = todayLogs.filter { $0.type == .water }.reduce(0.0) { $0 + $1.amount }
//        waterProgress = waterGoal > 0 ? (waterLogged / Double(waterGoal)) : 0
//        waterGoalText = "\(Int(waterLogged)) / \(waterGoal)ml"
//        
//        let activityGoal = 60.0
//        let activityLogged = todayLogs.filter { $0.type == .activity }.reduce(0.0) { $0 + $1.amount }
//        activityProgress = activityGoal > 0 ? (activityLogged / activityGoal) : 0
//        
//        let fedTimes = todayLogs.filter { $0.type == .food }.map { log -> (h: Int, m: Int) in
//            let components = Calendar.current.dateComponents([.hour, .minute], from: log.date)
//            return (h: components.hour ?? 0, m: components.minute ?? 0)
//        }
//        
//        let now = Calendar.current.dateComponents([.hour, .minute], from: Date())
//        let nowHour = now.hour ?? 0
//        let nowMinute = now.minute ?? 0
//        
//        let upcomingFeedings = pet.feedingSchedules
//            .filter { schedule in
//                !fedTimes.contains { fedHour, _ in fedHour == schedule.hour }
//            }
//            .sorted { ($0.hour, $0.minute) < ($1.hour, $1.minute) }
//            .filter { $0.hour > nowHour || ($0.hour == nowHour && $0.minute >= nowMinute) }
//        
//        if let next = upcomingFeedings.first {
//            self.nextFeedingInfo = "Next: \(next.name) at \(String(format: "%02d:%02d", next.hour, next.minute))"
//        } else {
//            self.nextFeedingInfo = "All feedings for today are complete!"
//        }
//    }
//    
//    func updateStreak() {
//        self.currentStreak = GamificationService.shared.getCurrentStreak()
//    }
//    
//    func logAction() {
//        guard let pet = selectedPet, let amount = Double(logAmount) else { return }
//        
//        var logType: LogType
//        switch logActionType {
//        case .food: logType = .food
//        case .water: logType = .water
//        case .activity: logType = .activity
//        }
//        
//        do {
//            try PersistenceService.shared.logEvent(for: pet.id, type: logType, amount: amount)
//            updateDashboard()
//            updateStreak()
//            logAmount = ""
//        } catch {
//            print("Failed to log event: \(error)")
//        }
//    }
//    
//    private func observePetChanges() {
//        notificationToken = pets.observe { [weak self] _ in
//            self?.updateSelectedPet()
//        }
//    }
//    
//    deinit {
//        notificationToken?.invalidate()
//    }
//}
//
//
//struct HomeView: View {
//    @StateObject private var viewModel = HomeViewModel()
//    
//    var body: some View {
//        NavigationView {
//            ZStack {
//                Color.appBackground.ignoresSafeArea()
//                
//                if viewModel.pets.isEmpty {
//                    emptyState
//                } else {
//                    dashboard
//                }
//            }
//            .navigationTitle("Home")
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button {
//                        viewModel.isShowingSettings = true
//                    } label: {
//                        Image(systemName: "gearshape")
//                    }
//                }
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    NavigationLink(destination: AchievementsView()) {
//                        Image(systemName: "star.circle")
//                    }
//                }
//            }
//            .tint(.accentColor)
//            .sheet(isPresented: $viewModel.showingLogSheet) {
//                LogActionView(
//                    type: viewModel.logActionType,
//                    amount: $viewModel.logAmount,
//                    onSave: viewModel.logAction
//                )
//            }
//
//            .sheet(isPresented: $viewModel.isShowingSettings) {
//                SettingsView()
//            }
//            .sheet(isPresented: $viewModel.isShowingAddPetSheet) {
//                 AddEditPetView(mode: .add) {
//                     // The view will refresh automatically due to @ObservedResults
//                 }
//            }
//        }
//    }
//    
//    private var dashboard: some View {
//        ScrollView {
//            VStack(spacing: 24) {
//                
//                TabView(selection: $viewModel.selectedPetIndex) {
//                    ForEach(viewModel.pets.indices, id: \.self) { index in
//                        PetCardView(pet: viewModel.pets[index])
//                            .padding(.horizontal, 30) // Adds padding so edges of other views are visible
//                            .tag(index)
//                    }
//                }
//                .tabViewStyle(.page(indexDisplayMode: .never))
//                .frame(height: 120)
//                
//                PageIndicator(
//                    numberOfPages: viewModel.pets.count,
//                    currentPage: viewModel.selectedPetIndex
//                )
//                
//                dailyProgressView
//                
//                upNextCard
//                
//                Spacer()
//            }
//            .padding(.top)
//        }
//    }
//    
//    private var dailyProgressView: some View {
//        VStack(alignment: .leading, spacing: 16) {
//            HStack {
//                Text("Today's Progress")
//                    .font(.headline)
//                Spacer()
//                Text("Streak: \(viewModel.currentStreak) 🔥")
//                    .font(.subheadline)
//                    .foregroundColor(.accentColor)
//                    .fontWeight(.bold)
//            }
//            
//            HStack(spacing: 12) {
//                ProgressRingView(title: "Food", progress: viewModel.foodProgress, goal: viewModel.foodGoalText, color: .accentColor)
//                ProgressRingView(title: "Water", progress: viewModel.waterProgress, goal: viewModel.waterGoalText, color: Color(hex: "#64C5EB"))
//                ProgressRingView(title: "Activity", progress: viewModel.activityProgress, goal: "60 min", color: Color(hex: "#FFC947"))
//            }
//            .padding()
//            .background(Color.elementBackground)
//            .cornerRadius(20)
//        }
//        .padding(.horizontal)
//    }
//    
//    private var upNextCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("QUICK ACTIONS")
//                .font(.caption)
//                .fontWeight(.bold)
//                .foregroundColor(.secondaryText)
//            
//            VStack(spacing: 12) {
//                HStack {
//                    Image(systemName: "timer")
//                        .font(.title2)
//                        .foregroundColor(.accentColor)
//                    
//                    Text(viewModel.nextFeedingInfo)
//                        .font(.headline)
//                        .fontWeight(.semibold)
//                        .foregroundColor(.primaryText)
//                    Spacer()
//                }
//                
//                HStack(spacing: 12) {
//                    quickActionButton(title: "Log Food", icon: "fork.knife", type: .food)
//                    quickActionButton(title: "Log Water", icon: "drop.fill", type: .water)
//                    quickActionButton(title: "Log Activity", icon: "figure.walk", type: .activity)
//                }
//            }
//            .padding()
//            .background(Color.elementBackground)
//            .cornerRadius(20)
//        }
//        .padding(.horizontal)
//    }
//    
//    private func quickActionButton(title: String, icon: String, type: LogActionType) -> some View {
//        Button {
//            viewModel.logActionType = type
//            viewModel.showingLogSheet = true
//        } label: {
//            VStack(spacing: 8) {
//                Image(systemName: icon)
//                Text(title)
//                    .font(.caption)
//                    .fontWeight(.medium)
//            }
//            .foregroundColor(.accentColor)
//            .frame(maxWidth: .infinity)
//            .padding(12)
//            .background(Color.accentColor.opacity(0.1))
//            .cornerRadius(12)
//        }
//    }
//    
//    private var emptyState: some View {
//        VStack(spacing: 20) {
//            Spacer()
//            Image(systemName: "house.heart")
//                .font(.system(size: 80))
//                .foregroundColor(.secondaryAccentColor)
//            
//            Text("Welcome to PlantMeal!")
//                .font(.title)
//                .fontWeight(.bold)
//                .foregroundColor(.primaryText)
//            
//            Text("Add your first pet to get started with personalized care and tracking.")
//                .font(.body)
//                .foregroundColor(.secondaryText)
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 40)
//            
//            Button {
//                viewModel.isShowingAddPetSheet = true
//            } label: {
//                 Label("Add Your First Pet", systemImage: "plus.circle.fill")
//                    .fontWeight(.semibold)
//                    .foregroundColor(.white)
//                    .padding()
//                    .frame(maxWidth: .infinity)
//                    .background(Color.accentColor)
//                    .cornerRadius(12)
//                    .padding(.horizontal, 40)
//            }
//            .padding(.top)
//
//            Spacer()
//        }
//        .padding(.top, 40)
//    }
//}
//
//// MARK: - Helper Views
//
//struct PageIndicator: View {
//    let numberOfPages: Int
//    let currentPage: Int
//    
//    var body: some View {
//        HStack(spacing: 8) {
//            ForEach(0..<numberOfPages, id: \.self) { index in
//                Circle()
//                    .fill(index == currentPage ? Color.accentColor : Color.secondaryAccentColor)
//                    .frame(width: 8, height: 8)
//                    .animation(.spring(), value: currentPage)
//            }
//        }
//    }
//}
//
//struct FeatureRow: View {
//    let icon: String
//    let title: String
//    let subtitle: String
//    
//    var body: some View {
//        HStack(spacing: 16) {
//            Image(systemName: icon)
//                .font(.title2)
//                .foregroundColor(.accentColor)
//                .frame(width: 50)
//            
//            VStack(alignment: .leading) {
//                Text(title)
//                    .font(.headline)
//                    .foregroundColor(.primaryText)
//                Text(subtitle)
//                    .font(.subheadline)
//                    .foregroundColor(.secondaryText)
//            }
//        }
//        .padding(.horizontal, 40)
//    }
//}

// MARK: - HomeView.swift

import SwiftUI
import RealmSwift

@MainActor
class HomeViewModel: ObservableObject {
    @ObservedResults(Pet.self, sortDescriptor: SortDescriptor(keyPath: "name", ascending: true)) var pets
    @Published var selectedPet: Pet?
    @Published var selectedPetIndex: Int = 0 {
        didSet {
            updateSelectedPet()
        }
    }
    
    @Published var foodProgress: Double = 0
    @Published var waterProgress: Double = 0
    @Published var activityProgress: Double = 0
    
    @Published var foodGoalText: String = "0g"
    @Published var waterGoalText: String = "0ml"
    
    @Published var nextFeedingInfo: String = "No plan yet"
    @Published var currentStreak: Int = 0
    
    @Published var showingLogSheet = false
    @Published var logActionType: LogActionType = .food
    @Published var logAmount: String = ""
    
    @Published var isShowingSettings = false
    @Published var isShowingAddPetSheet = false // For empty state
    
    private var notificationToken: NotificationToken?
    
    init() {
        updateSelectedPet()
        updateStreak()
        observePetChanges()
    }
    
    private func updateSelectedPet() {
        guard !pets.isEmpty, selectedPetIndex < pets.count else {
            selectedPet = nil
            updateDashboard()
            return
        }
        selectedPet = pets[selectedPetIndex]
        updateDashboard()
    }
    
    func updateDashboard() {
        guard let pet = selectedPet else {
            foodProgress = 0
            waterProgress = 0
            activityProgress = 0
            foodGoalText = "0g"
            waterGoalText = "0ml"
            nextFeedingInfo = "No plan yet"
            return
        }
        
        guard let todayLogs = PersistenceService.shared.fetchLogEntries(for: pet.id, on: Date()) else {
            foodProgress = 0
            waterProgress = 0
            activityProgress = 0
            return
        }
        
        let totalFoodGoal = pet.feedingSchedules.reduce(0) { $0 + $1.portionInGrams }
        let foodLogged = todayLogs.filter { $0.type == .food }.reduce(0.0) { $0 + $1.amount }
        foodProgress = totalFoodGoal > 0 ? (foodLogged / Double(totalFoodGoal)) : 0
        foodGoalText = "\(Int(foodLogged)) / \(totalFoodGoal)g"
        
        let waterGoal = pet.dailyWaterGoal ?? 1000
        let waterLogged = todayLogs.filter { $0.type == .water }.reduce(0.0) { $0 + $1.amount }
        waterProgress = waterGoal > 0 ? (waterLogged / Double(waterGoal)) : 0
        waterGoalText = "\(Int(waterLogged)) / \(waterGoal)ml"
        
        let activityGoal = 60.0
        let activityLogged = todayLogs.filter { $0.type == .activity }.reduce(0.0) { $0 + $1.amount }
        activityProgress = activityGoal > 0 ? (activityLogged / activityGoal) : 0
        
        let fedTimes = todayLogs.filter { $0.type == .food }.map { log -> (h: Int, m: Int) in
            let components = Calendar.current.dateComponents([.hour, .minute], from: log.date)
            return (h: components.hour ?? 0, m: components.minute ?? 0)
        }
        
        let now = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let nowHour = now.hour ?? 0
        let nowMinute = now.minute ?? 0
        
        let upcomingFeedings = pet.feedingSchedules
            .filter { schedule in
                !fedTimes.contains { fedHour, _ in fedHour == schedule.hour }
            }
            .sorted { ($0.hour, $0.minute) < ($1.hour, $1.minute) }
            .filter { $0.hour > nowHour || ($0.hour == nowHour && $0.minute >= nowMinute) }
        
        if let next = upcomingFeedings.first {
            self.nextFeedingInfo = "Next: \(next.name) at \(String(format: "%02d:%02d", next.hour, next.minute))"
        } else {
            self.nextFeedingInfo = "All feedings for today are complete!"
        }
    }
    
    func updateStreak() {
        self.currentStreak = GamificationService.shared.getCurrentStreak()
    }
    
    func logAction() {
        guard let pet = selectedPet, let amount = Double(logAmount) else { return }
        
        var logType: LogType
        switch logActionType {
        case .food: logType = .food
        case .water: logType = .water
        case .activity: logType = .activity
        }
        
        do {
            try PersistenceService.shared.logEvent(for: pet.id, type: logType, amount: amount)
            updateDashboard()
            updateStreak()
            logAmount = ""
        } catch {
            print("Failed to log event: \(error)")
        }
    }
    
    private func observePetChanges() {
        notificationToken = pets.observe { [weak self] _ in
            self?.updateSelectedPet()
        }
    }
    
    deinit {
        notificationToken?.invalidate()
    }
}


struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if viewModel.pets.isEmpty {
                    emptyState
                } else {
                    dashboard
                }
            }
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        viewModel.isShowingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: AchievementsView()) {
                        Image(systemName: "star.circle")
                    }
                }
            }
            .tint(.accentColor)
            .sheet(isPresented: $viewModel.showingLogSheet) {
                LogActionView(
                    type: viewModel.logActionType,
                    amount: $viewModel.logAmount,
                    onSave: viewModel.logAction
                )
            }

            .sheet(isPresented: $viewModel.isShowingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $viewModel.isShowingAddPetSheet) {
                 AddEditPetView(mode: .add) {
                 }
            }
        }
    }
    
    private var dashboard: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                TabView(selection: $viewModel.selectedPetIndex) {
                    ForEach(viewModel.pets.indices, id: \.self) { index in
                        PetCardView(pet: viewModel.pets[index])
                            .padding(.horizontal, 30)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 120)
                
                PageIndicator(
                    numberOfPages: viewModel.pets.count,
                    currentPage: viewModel.selectedPetIndex
                )
                
                dailyProgressView
                
                upNextCard
                
                Spacer()
            }
            .padding(.top)
        }
    }
    
    private var dailyProgressView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Progress")
                    .font(.headline)
                Spacer()
                Text("Streak: \(viewModel.currentStreak) 🔥")
                    .font(.subheadline)
                    .foregroundColor(.accentColor)
                    .fontWeight(.bold)
            }
            
            HStack(spacing: 12) {
                Spacer()
                
                ProgressRingView(title: "Food", progress: viewModel.foodProgress, goal: viewModel.foodGoalText, color: .accentColor)
                Spacer()
                ProgressRingView(title: "Water", progress: viewModel.waterProgress, goal: viewModel.waterGoalText, color: Color(hex: "#64C5EB"))
                Spacer()
                ProgressRingView(title: "Activity", progress: viewModel.activityProgress, goal: "60 min", color: Color(hex: "#FFC947"))
                Spacer()
            }
        }
        .padding()
        .background(Color.elementBackground)
        .cornerRadius(20)
        .padding(.horizontal)
    }
    
    private var upNextCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("QUICK ACTIONS")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.secondaryText)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "timer")
                        .font(.title2)
                        .foregroundColor(.accentColor)
                    
                    Text(viewModel.nextFeedingInfo)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primaryText)
                    Spacer()
                }
                
                HStack(spacing: 12) {
                    quickActionButton(title: "Log Food", icon: "fork.knife", type: .food)
                    quickActionButton(title: "Log Water", icon: "drop.fill", type: .water)
                    quickActionButton(title: "Log Activity", icon: "figure.walk", type: .activity)
                }
            }
            .padding()
            .background(Color.elementBackground)
            .cornerRadius(20)
            .padding(.horizontal)
        }
    }
    
    private func quickActionButton(title: String, icon: String, type: LogActionType) -> some View {
        Button {
            viewModel.logActionType = type
            viewModel.showingLogSheet = true
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(.accentColor)
            .frame(maxWidth: .infinity)
            .padding(12)
            .background(Color.accentColor.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "house.heart")
                .font(.system(size: 80))
                .foregroundColor(.secondaryAccentColor)
            
            Text("Welcome to PlantMeal!")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primaryText)
            
            Text("Add your first pet to get started with personalized care and tracking.")
                .font(.body)
                .foregroundColor(.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button {
                viewModel.isShowingAddPetSheet = true
            } label: {
                 Label("Add Your First Pet", systemImage: "plus.circle.fill")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.accentColor)
                    .cornerRadius(12)
                    .padding(.horizontal, 40)
            }
            .padding(.top)

            Spacer()
        }
        .padding(.top, 40)
    }
}

// MARK: - Helper Views

struct PageIndicator: View {
    let numberOfPages: Int
    let currentPage: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<numberOfPages, id: \.self) { index in
                Circle()
                    .fill(index == currentPage ? Color.accentColor : Color.secondaryAccentColor)
                    .frame(width: 8, height: 8)
                    .animation(.spring(), value: currentPage)
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
                .frame(width: 50)
            
            VStack(alignment: .leading) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primaryText)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            }
        }
        .padding(.horizontal, 40)
    }
}
