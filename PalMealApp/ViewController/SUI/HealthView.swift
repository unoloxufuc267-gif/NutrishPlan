//// MARK: - HealthView.swift
//
//import SwiftUI
//import RealmSwift
//import Charts
//
//@MainActor
//class HealthViewModel: ObservableObject {
//    @ObservedResults(Pet.self, sortDescriptor: SortDescriptor(keyPath: "name", ascending: true)) var pets
//    @Published var selectedPet: Pet? {
//        didSet {
//            loadHealthData()
//        }
//    }
//    
//    @Published var weightEntries: [WeightEntry] = []
//    @Published var healthRecords: [HealthRecord] = []
//    
//    @Published var isShowingAddSheet = false
//    @Published var sheetMode: HealthSheetMode = .addWeight
//    
//    private var weightNotificationToken: NotificationToken?
//    private var recordsNotificationToken: NotificationToken?
//    
//    init() {
//        if let firstPet = pets.first {
//            selectedPet = firstPet
//        } else {
//            loadHealthData()
//        }
//    }
//    
//    private func loadHealthData() {
//        weightNotificationToken?.invalidate()
//        recordsNotificationToken?.invalidate()
//
//        guard let petId = selectedPet?.id else {
//            self.weightEntries = []
//            self.healthRecords = []
//            return
//        }
//        
//        if let weightResults = PersistenceService.shared.fetchWeightEntries(for: petId) {
//            self.weightEntries = Array(weightResults)
//            weightNotificationToken = weightResults.observe { [weak self] _ in
//                self?.weightEntries = Array(weightResults)
//            }
//        } else {
//            self.weightEntries = []
//        }
//        
//        if let recordResults = PersistenceService.shared.fetchHealthRecords(for: petId) {
//            self.healthRecords = Array(recordResults)
//            recordsNotificationToken = recordResults.observe { [weak self] _ in
//                self?.healthRecords = Array(recordResults)
//            }
//        } else {
//            self.healthRecords = []
//        }
//    }
//    
//    deinit {
//        weightNotificationToken?.invalidate()
//        recordsNotificationToken?.invalidate()
//    }
//}
//
//enum HealthSheetMode {
//    case addWeight, addRecord
//}
//
//struct HealthView: View {
//    @StateObject private var viewModel = HealthViewModel()
//    
//    var body: some View {
//        NavigationView {
//            ZStack {
//                Color.appBackground.ignoresSafeArea()
//                
//                ScrollView {
//                    VStack(spacing: 24) {
//                        if !viewModel.pets.isEmpty {
//                            CustomPetPicker(selectedPet: $viewModel.selectedPet)
//                                .padding(.vertical)
//                        } else {
//                            Text("Add a pet to track health data.")
//                                .foregroundColor(.secondaryText)
//                                .padding()
//                        }
//                        
//                        weightChartSection
//                        healthRecordsSection
//                    }
//                }
//            }
//            .navigationTitle("Health")
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Menu {
//                        Button("Log Weight") {
//                            viewModel.sheetMode = .addWeight
//                            viewModel.isShowingAddSheet = true
//                        }
//                        Button("Add Health Record") {
//                            viewModel.sheetMode = .addRecord
//                            viewModel.isShowingAddSheet = true
//                        }
//                    } label: {
//                        Image(systemName: "plus")
//                    }
//                    .disabled(viewModel.selectedPet == nil)
//                }
//            }
//            .sheet(isPresented: $viewModel.isShowingAddSheet) {
//                if let pet = viewModel.selectedPet {
//                    // We pass the pet ID to the sheets to avoid frozen object issues
//                    switch viewModel.sheetMode {
//                    case .addWeight:
//                        AddWeightView(petId: pet.id)
//                    case .addRecord:
//                        AddHealthRecordView(petId: pet.id)
//                    }
//                }
//            }
//            .tint(.accentColor)
//        }
//    }
//    
//    @ViewBuilder
//    private var weightChartSection: some View {
//        VStack(alignment: .leading) {
//            Text("Weight Trend (kg)")
//                .font(.headline)
//                .padding(.horizontal)
//            
//            if viewModel.weightEntries.count < 2 {
//                emptyChartState
//            } else {
//                Chart(viewModel.weightEntries) { entry in
//                    LineMark(x: .value("Date", entry.date), y: .value("Weight", entry.weight))
//                        .foregroundStyle(Color.accentColor)
//                    PointMark(x: .value("Date", entry.date), y: .value("Weight", entry.weight))
//                        .foregroundStyle(Color.accentColor)
//                }
//                .chartYScale(domain: .automatic(includesZero: false))
//                .frame(height: 250)
//                .padding()
//                .background(Color.elementBackground)
//                .cornerRadius(20)
//                .padding(.horizontal)
//            }
//        }
//    }
//    
//    @ViewBuilder
//    private var healthRecordsSection: some View {
//        VStack(alignment: .leading) {
//            Text("Health Records")
//                .font(.headline)
//                .padding(.horizontal)
//            
//            if viewModel.healthRecords.isEmpty {
//                Text("No records added yet. Tap '+' to add one.")
//                    .font(.subheadline)
//                    .foregroundColor(.secondaryText)
//                    .padding()
//                    .frame(maxWidth: .infinity)
//                    .background(Color.elementBackground)
//                    .cornerRadius(20)
//                    .padding(.horizontal)
//            } else {
//                VStack(spacing: 12) {
//                    ForEach(viewModel.healthRecords) { record in
//                        HealthRecordRow(record: record)
//                    }
//                }
//                .padding(.horizontal)
//            }
//        }
//    }
//    
//    private var emptyChartState: some View {
//        Text("Add at least two weight entries to see a trend.")
//            .font(.subheadline)
//            .foregroundColor(.secondaryText)
//            .padding()
//            .frame(maxWidth: .infinity)
//            .background(Color.elementBackground)
//            .cornerRadius(20)
//            .padding(.horizontal)
//    }
//}
//
//// MARK: - Subviews for Health Screen
//
//struct HealthRecordRow: View {
//    let record: HealthRecord
//    
//    var body: some View {
//        HStack {
//            Image(systemName: record.type.icon)
//                .font(.title2)
//                .foregroundColor(.accentColor)
//                .frame(width: 40)
//            
//            VStack(alignment: .leading) {
//                Text(record.title)
//                    .font(.headline)
//                Text(record.date, style: .date)
//                    .font(.subheadline)
//                    .foregroundColor(.secondaryText)
//            }
//            Spacer()
//        }
//        .padding()
//        .background(Color.elementBackground)
//        .cornerRadius(16)
//    }
//}
//
//struct AddWeightView: View {
//    let petId: UUID
//    @Environment(\.dismiss) private var dismiss
//    @State private var weight: String = ""
//    
//    var body: some View {
//        NavigationView {
//            Form {
//                Section(header: Text("New Weight Entry")) {
//                    TextField("Weight (kg)", text: $weight)
//                        .keyboardType(.decimalPad)
//                }
//            }
//            .navigationTitle("Log Weight")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save") {
//                        if let weightDouble = Double(weight) {
//                            try? PersistenceService.shared.logWeight(for: petId, weight: weightDouble)
//                            dismiss()
//                        }
//                    }
//                    .disabled(weight.isEmpty)
//                }
//            }
//        }
//        .tint(.accentColor)
//    }
//}
//
//struct AddHealthRecordView: View {
//    let petId: UUID
//    @Environment(\.dismiss) private var dismiss
//    
//    @State private var date = Date()
//    @State private var type: HealthRecordType = .symptom
//    @State private var title: String = ""
//    @State private var notes: String = ""
//    
//    var body: some View {
//        NavigationView {
//            Form {
//                Section {
//                    DatePicker("Date", selection: $date, displayedComponents: .date)
//                    Picker("Record Type", selection: $type) {
//                        ForEach(HealthRecordType.allCases, id: \.self) {
//                            Text($0.rawValue).tag($0)
//                        }
//                    }
//                }
//                Section(header: Text("Details")) {
//                    TextField("Title (e.g., Annual Check-up, Sneezing)", text: $title)
//                    TextEditor(text: $notes)
//                        .frame(height: 150)
//                        .overlay(
//                             VStack {
//                                 if notes.isEmpty {
//                                     Text("Notes (optional)")
//                                         .foregroundColor(Color(UIColor.placeholderText))
//                                         .padding(.top, 8)
//                                         .padding(.leading, 5)
//                                 }
//                                 Spacer()
//                             }
//                         )
//                }
//            }
//            .navigationTitle("New Health Record")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save") {
//                        try? PersistenceService.shared.logHealthRecord(for: petId, date: date, type: type, title: title, notes: notes)
//                        dismiss()
//                    }
//                    .disabled(title.isEmpty)
//                }
//            }
//        }
//        .tint(.accentColor)
//    }
//}
//
//
//
//
//


//// MARK: - HealthView.swift
//
//import SwiftUI
//import RealmSwift
//import Charts
//import PhotosUI
//
//// MARK: - ViewModel
//
//@MainActor
//class HealthViewModel: ObservableObject {
//    @ObservedResults(Pet.self, sortDescriptor: SortDescriptor(keyPath: "name", ascending: true)) var pets
//    @Published var selectedPet: Pet? {
//        didSet {
//            loadHealthData()
//        }
//    }
//    
//    @Published var weightEntries: [WeightEntry] = []
//    @Published var healthRecords: [HealthRecord] = []
//    @Published var reminders: [Reminder] = []
//    
//    @Published var isShowingSheet = false
//    @Published var sheetMode: HealthSheetMode = .addWeight
//    
//    @Published var weightAnalysis: GeminiService.WeightAnalysisResponse?
//    @Published var isAnalysisLoading = false
//    
//    private var weightNotificationToken: NotificationToken?
//    private var recordsNotificationToken: NotificationToken?
//    private var remindersNotificationToken: NotificationToken?
//    
//    init() {
//        if let firstPet = pets.first {
//            selectedPet = firstPet
//        } else {
//            loadHealthData()
//        }
//    }
//    
//    func loadHealthData() {
//        weightNotificationToken?.invalidate()
//        recordsNotificationToken?.invalidate()
//        remindersNotificationToken?.invalidate()
//        weightAnalysis = nil
//
//        guard let petId = selectedPet?.id else {
//            self.weightEntries = []
//            self.healthRecords = []
//            self.reminders = []
//            return
//        }
//        
//        if let results = PersistenceService.shared.fetchWeightEntries(for: petId) {
//            self.weightEntries = Array(results)
//            weightNotificationToken = results.observe { [weak self] _ in self?.weightEntries = Array(results) }
//        } else { self.weightEntries = [] }
//        
//        if let results = PersistenceService.shared.fetchHealthRecords(for: petId) {
//            self.healthRecords = Array(results)
//            recordsNotificationToken = results.observe { [weak self] _ in self?.healthRecords = Array(results) }
//        } else { self.healthRecords = [] }
//        
//        if let results = PersistenceService.shared.fetchReminders(for: petId) {
//            self.reminders = Array(results)
//            remindersNotificationToken = results.observe { [weak self] _ in self?.reminders = Array(results) }
//        } else { self.reminders = [] }
//    }
//    
//    func getWeightAnalysis() async {
//        guard let pet = selectedPet, !weightEntries.isEmpty else { return }
//        isAnalysisLoading = true
//        do {
//            weightAnalysis = try await GeminiService.shared.analyzeWeight(
//                petType: pet.type,
//                breed: pet.breed,
//                age: pet.ageString,
//                currentWeight: weightEntries.last!.weight // Use the latest weight entry
//            )
//        } catch {
//            print("Failed to get weight analysis: \(error)")
//            // Optionally show an alert to the user
//        }
//        isAnalysisLoading = false
//    }
//    
//    deinit {
//        weightNotificationToken?.invalidate()
//        recordsNotificationToken?.invalidate()
//        remindersNotificationToken?.invalidate()
//    }
//}
//
//// MARK: - Main View
//
//enum HealthSheetMode: Identifiable {
//    case addWeight, addRecord, addReminder
//    var id: Self { self }
//}
//
//struct HealthView: View {
//    @StateObject private var viewModel = HealthViewModel()
//    
//    var body: some View {
//        NavigationView {
//            ZStack {
//                Color.appBackground.ignoresSafeArea()
//                
//                if viewModel.pets.isEmpty {
//                    emptyState
//                } else {
//                    content
//                }
//            }
//            .navigationTitle("Health")
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Menu {
//                        Button("Log Weight") { viewModel.sheetMode = .addWeight; viewModel.isShowingSheet = true }
//                        Button("Add Health Record") { viewModel.sheetMode = .addRecord; viewModel.isShowingSheet = true }
//                        Button("Set Reminder") { viewModel.sheetMode = .addReminder; viewModel.isShowingSheet = true }
//                    } label: {
//                        Image(systemName: "plus")
//                    }
//                    .disabled(viewModel.selectedPet == nil)
//                }
//            }
//            .sheet(isPresented: $viewModel.isShowingSheet) {
//                if let pet = viewModel.selectedPet {
//                    switch viewModel.sheetMode {
//                    case .addWeight: AddWeightView(petId: pet.id)
//                    case .addRecord: AddHealthRecordView(petId: pet.id)
//                    case .addReminder: AddReminderView(petId: pet.id)
//                    }
//                }
//            }
//            .tint(.accentColor)
//        }
//    }
//    
//    private var content: some View {
//        ScrollView {
//            VStack(spacing: 24) {
//                CustomPetPicker(selectedPet: $viewModel.selectedPet)
//                    .padding(.vertical)
//                
//                weightChartSection
//                remindersSection
//                healthRecordsSection
//            }
//            .padding(.bottom)
//        }
//    }
//    
//    @ViewBuilder
//    private var weightChartSection: some View {
//        VStack(alignment: .leading, spacing: 16) {
//            Text("Weight Trend (kg)").font(.headline).padding(.horizontal)
//            
//            VStack(spacing: 16) {
//                if viewModel.weightEntries.count < 2 {
//                    Text("Add at least two weight entries to see a trend.")
//                        .font(.subheadline)
//                        .foregroundColor(.secondaryText)
//                        .multilineTextAlignment(.center)
//                        .padding()
//                        .frame(maxWidth: .infinity, minHeight: 60)
//                        .background(Color.elementBackground)
//                        .cornerRadius(20)
//                        .padding(.horizontal)
//                } else {
//                    Chart {
//                        ForEach(viewModel.weightEntries) { entry in
//                            LineMark(x: .value("Date", entry.date), y: .value("Weight", entry.weight))
//                                .foregroundStyle(Color.accentColor)
//                            PointMark(x: .value("Date", entry.date), y: .value("Weight", entry.weight))
//                                .foregroundStyle(Color.accentColor)
//                        }
//                        
//                        ForEach(viewModel.healthRecords.filter { $0.type == .symptom }) { record in
//                            if let weightOnDate = findWeight(for: record.date) {
//                                PointMark(x: .value("Date", record.date), y: .value("Weight", weightOnDate))
//                                    .foregroundStyle(.red.opacity(0.5))
//                                    .annotation(position: .top) {
//                                        Text(record.title)
//                                            .font(.caption)
//                                            .foregroundColor(.red)
//                                            .padding(4)
//                                            .background(Color.white.opacity(0.7))
//                                            .cornerRadius(4)
//                                    }
//                            }
//                        }
//                    }
//                    .chartYScale(domain: .automatic(includesZero: false))
//                    .frame(height: 250)
//                    .padding(.top)
//                }
//                
//                if !viewModel.weightEntries.isEmpty {
//                    Divider()
//                    aiAnalysisSection
//                }
//            }
//            .padding([.horizontal, .bottom])
//            .background(Color.elementBackground)
//            .cornerRadius(20)
//            .padding(.horizontal)
//        }
//    }
//    
//    private func findWeight(for date: Date) -> Double? {
//        let sortedEntries = viewModel.weightEntries.sorted { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }
//        return sortedEntries.first?.weight
//    }
//    
//    @ViewBuilder
//    private var aiAnalysisSection: some View {
//        HStack {
//            VStack(alignment: .leading, spacing: 4) {
//                if viewModel.isAnalysisLoading {
//                    ProgressView()
//                } else if let analysis = viewModel.weightAnalysis {
//                    Text("**Ideal Range:** \(analysis.idealWeightRange)")
//                    Text("**Assessment:** \(analysis.assessment)")
//                } else {
//                    Text("Get an AI-powered analysis of your pet's current weight based on its breed and age.")
//                }
//            }
//            .font(.caption)
//            .foregroundColor(.secondaryText)
//            
//            Spacer()
//            
//            if !viewModel.isAnalysisLoading {
//                Button {
//                    Task { await viewModel.getWeightAnalysis() }
//                } label: {
//                    Image(systemName: "sparkles")
//                        .font(.headline)
//                }
//                .tint(.accentColor)
//            }
//        }
//    }
//    
//    @ViewBuilder
//    private var remindersSection: some View {
//        VStack(alignment: .leading, spacing: 16) {
//            Text("Upcoming Reminders").font(.headline).padding(.horizontal)
//            
//            if viewModel.reminders.isEmpty {
//                Text("No reminders set. Tap '+' to add one.")
//                    .font(.subheadline)
//                    .foregroundColor(.secondaryText)
//                    .multilineTextAlignment(.center)
//                    .padding()
//                    .frame(maxWidth: .infinity, minHeight: 60)
//                    .background(Color.elementBackground)
//                    .cornerRadius(20)
//                    .padding(.horizontal)
//            } else {
//                VStack(spacing: 12) {
//                    ForEach(viewModel.reminders.prefix(3)) { reminder in
//                        ReminderRow(reminder: reminder)
//                    }
//                }
//                .padding(.horizontal)
//            }
//        }
//    }
//    
//    @ViewBuilder
//    private var healthRecordsSection: some View {
//        VStack(alignment: .leading, spacing: 16) {
//            Text("Health Records").font(.headline).padding(.horizontal)
//            
//            if viewModel.healthRecords.isEmpty {
//                Text("No records added yet. Tap '+' to add one.")
//                    .font(.subheadline)
//                    .foregroundColor(.secondaryText)
//                    .multilineTextAlignment(.center)
//                    .padding()
//                    .frame(maxWidth: .infinity, minHeight: 60)
//                    .background(Color.elementBackground)
//                    .cornerRadius(20)
//                    .padding(.horizontal)
//            } else {
//                VStack(spacing: 12) {
//                    ForEach(viewModel.healthRecords.prefix(3)) { record in
//                        HealthRecordRow(record: record)
//                    }
//                }
//                .padding(.horizontal)
//            }
//        }
//    }
//    
//    private var emptyState: some View {
//        VStack {
//            Spacer()
//            Image(systemName: "heart.text.square")
//                .font(.system(size: 80))
//                .foregroundColor(.secondaryAccentColor)
//            Text("Health Hub")
//                .font(.title).fontWeight(.bold)
//            Text("Add a pet on the 'AI Plan' tab to begin tracking their weight, symptoms, and medical records.")
//                .font(.body)
//                .foregroundColor(.secondaryText)
//                .multilineTextAlignment(.center)
//                .padding()
//            Spacer()
//        }
//        .padding()
//    }
//}
//
//
//
//struct ReminderRow: View {
//    @ObservedRealmObject var reminder: Reminder
//    
//    var isOverdue: Bool {
//        !reminder.isCompleted && reminder.date.startOfDay < Date().startOfDay
//    }
//    
//    var body: some View {
//        HStack(spacing: 16) {
//            Button {
//                try? PersistenceService.shared.toggleReminderCompletion(reminder)
//            } label: {
//                Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
//                    .font(.title2)
//                    .foregroundColor(reminder.isCompleted ? .green : .secondaryText)
//            }
//            .buttonStyle(.plain)
//            
//            VStack(alignment: .leading, spacing: 4) {
//                Text(reminder.title)
//                    .font(.headline)
//                    .foregroundColor(.primaryText)
//                    .strikethrough(reminder.isCompleted, color: .secondaryText)
//                
//                HStack(spacing: 4) {
//                    Image(systemName: "calendar")
//                    Text(reminder.date, style: .date)
//                }
//                .font(.subheadline)
//                .foregroundColor(isOverdue ? .red : .secondaryText)
//            }
//            
//            Spacer()
//            
//            Text(reminder.type.rawValue)
//                .font(.caption)
//                .fontWeight(.medium)
//                .padding(.horizontal, 8)
//                .padding(.vertical, 4)
//                .background((isOverdue ? Color.red : Color.accentColor).opacity(0.1))
//                .foregroundColor(isOverdue ? .red : .accentColor)
//                .cornerRadius(8)
//        }
//        .padding()
//        .background(Color.elementBackground)
//        .cornerRadius(16)
//        .opacity(reminder.isCompleted ? 0.6 : 1.0)
//        .animation(.default, value: reminder.isCompleted)
//    }
//}
//
//struct HealthRecordRow: View {
//    let record: HealthRecord
//    
//    var body: some View {
//        HStack(spacing: 16) {
//            Image(systemName: record.type.icon)
//                .font(.title2)
//                .foregroundColor(.accentColor)
//                .frame(width: 40, height: 40)
//                .background(Color.accentColor.opacity(0.1))
//                .clipShape(Circle())
//            
//            VStack(alignment: .leading) {
//                Text(record.title)
//                    .font(.headline)
//                    .foregroundColor(.primaryText)
//                
//                Text(record.date, style: .date)
//                    .font(.subheadline)
//                    .foregroundColor(.secondaryText)
//            }
//            
//            Spacer()
//            
//            Image(systemName: "chevron.right")
//                .foregroundColor(.secondaryText.opacity(0.5))
//        }
//        .padding()
//        .background(Color.elementBackground)
//        .cornerRadius(16)
//    }
//}
//
//// MARK: - Sheet Views
//
//struct AddWeightView: View {
//    let petId: UUID
//    @Environment(\.dismiss) private var dismiss
//    @State private var weight: String = ""
//    
//    var body: some View {
//        NavigationView {
//            Form {
//                Section(header: Text("New Weight Entry")) {
//                    TextField("Weight (kg)", text: $weight)
//                        .keyboardType(.decimalPad)
//                }
//            }
//            .navigationTitle("Log Weight")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save") {
//                        if let weightDouble = Double(weight) {
//                            try? PersistenceService.shared.logWeight(for: petId, weight: weightDouble)
//                            dismiss()
//                        }
//                    }
//                    .disabled(weight.isEmpty)
//                }
//            }
//        }
//        .tint(.accentColor)
//    }
//}
//
//struct AddReminderView: View {
//    let petId: UUID
//    @Environment(\.dismiss) private var dismiss
//    
//    @State private var title = ""
//    @State private var type: ReminderType = .medication
//    @State private var date = Date()
//    @State private var repeatLogic: ReminderRepeatLogic = .never
//    @State private var notes = ""
//    
//    var body: some View {
//        NavigationView {
//            Form {
//                Section(header: Text("Reminder Details")) {
//                    TextField("Title (e.g., Flea Treatment)", text: $title)
//                    Picker("Type", selection: $type) {
//                        ForEach(ReminderType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
//                    }
//                }
//                Section {
//                    DatePicker("Date", selection: $date)
//                    Picker("Repeat", selection: $repeatLogic) {
//                        ForEach(ReminderRepeatLogic.allCases, id: \.self) { Text($0.rawValue).tag($0) }
//                    }
//                }
//                Section(header: Text("Notes")) {
//                    TextEditor(text: $notes)
//                        .frame(height: 100)
//                }
//            }
//            .navigationTitle("New Reminder")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save") {
//                        try? PersistenceService.shared.saveReminder(for: petId, title: title, type: type, date: date, repeatLogic: repeatLogic, notes: notes.isEmpty ? nil : notes)
//                        dismiss()
//                    }
//                    .disabled(title.isEmpty)
//                }
//            }
//        }
//        .tint(.accentColor)
//    }
//}
//
//struct AddHealthRecordView: View {
//    let petId: UUID
//    @Environment(\.dismiss) private var dismiss
//    
//    @State private var date = Date()
//    @State private var type: HealthRecordType = .symptom
//    @State private var title: String = ""
//    @State private var notes: String = ""
//    
//    @State private var selectedPhotoItem: PhotosPickerItem?
//    @State private var documentData: Data?
//    
//    var body: some View {
//        NavigationView {
//            Form {
//                Section {
//                    DatePicker("Date", selection: $date, displayedComponents: .date)
//                    Picker("Record Type", selection: $type) {
//                        ForEach(HealthRecordType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
//                    }
//                }
//                Section(header: Text("Details")) {
//                    TextField("Title (e.g., Annual Check-up, Sneezing)", text: $title)
//                    if type == .document {
//                        PhotosPicker("Select Document Photo", selection: $selectedPhotoItem, matching: .images)
//                        if let docData = documentData, let image = UIImage(data: docData) {
//                            Image(uiImage: image).resizable().scaledToFit().frame(height: 100)
//                        }
//                    }
//                    TextEditor(text: $notes).frame(height: 100)
//                }
//            }
//            .navigationTitle("New Health Record")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save") {
//                        try? PersistenceService.shared.logHealthRecord(for: petId, date: date, type: type, title: title, notes: notes.isEmpty ? nil : notes) // Added documentData later
//                        dismiss()
//                    }
//                    .disabled(title.isEmpty)
//                }
//            }
//            .onChange(of: selectedPhotoItem) { newItem in
//                Task {
//                    documentData = try? await newItem?.loadTransferable(type: Data.self)
//                }
//            }
//        }
//        .tint(.accentColor)
//    }
//}
//
//// MARK: - Date extension for isOverdue logic
//
//extension Date {
//    var startOfDay: Date {
//        return Calendar.current.startOfDay(for: self)
//    }
//}


// MARK: - HealthView.swift

import SwiftUI
import RealmSwift
import Charts
import PhotosUI

// MARK: - ViewModel

@MainActor
class HealthViewModel: ObservableObject {
    @ObservedResults(Pet.self, sortDescriptor: SortDescriptor(keyPath: "name", ascending: true)) var pets
    @Published var selectedPet: Pet? {
        didSet {
            loadHealthData()
        }
    }
    
    @Published var weightEntries: [WeightEntry] = []
    @Published var healthRecords: [HealthRecord] = []
    @Published var reminders: [Reminder] = []
    
    @Published var isShowingSheet = false
    @Published var sheetMode: HealthSheetMode = .addWeight
    
    @Published var weightAnalysis: GeminiService.WeightAnalysisResponse?
    @Published var isAnalysisLoading = false
    
    private var weightNotificationToken: NotificationToken?
    private var recordsNotificationToken: NotificationToken?
    private var remindersNotificationToken: NotificationToken?
    
    init() {
        if let firstPet = pets.first {
            selectedPet = firstPet
        } else {
            loadHealthData()
        }
    }
    
    func loadHealthData() {
        weightNotificationToken?.invalidate()
        recordsNotificationToken?.invalidate()
        remindersNotificationToken?.invalidate()
        weightAnalysis = nil

        guard let petId = selectedPet?.id else {
            self.weightEntries = []
            self.healthRecords = []
            self.reminders = []
            return
        }
        
        if let results = PersistenceService.shared.fetchWeightEntries(for: petId) {
            self.weightEntries = Array(results)
            weightNotificationToken = results.observe { [weak self] _ in self?.weightEntries = Array(results) }
        } else { self.weightEntries = [] }
        
        if let results = PersistenceService.shared.fetchHealthRecords(for: petId) {
            self.healthRecords = Array(results)
            recordsNotificationToken = results.observe { [weak self] _ in self?.healthRecords = Array(results) }
        } else { self.healthRecords = [] }
        
        if let results = PersistenceService.shared.fetchReminders(for: petId) {
            self.reminders = Array(results)
            remindersNotificationToken = results.observe { [weak self] _ in self?.reminders = Array(results) }
        } else { self.reminders = [] }
    }
    
    func getWeightAnalysis() async {
        guard let pet = selectedPet, !weightEntries.isEmpty else { return }
        isAnalysisLoading = true
        do {
            weightAnalysis = try await GeminiService.shared.analyzeWeight(
                petType: pet.type,
                breed: pet.breed,
                age: pet.ageString,
                currentWeight: weightEntries.last!.weight
            )
        } catch {
            print("Failed to get weight analysis: \(error)")
        }
        isAnalysisLoading = false
    }
    
    deinit {
        weightNotificationToken?.invalidate()
        recordsNotificationToken?.invalidate()
        remindersNotificationToken?.invalidate()
    }
}

// MARK: - Main View

enum HealthSheetMode: Identifiable {
    case addWeight, addRecord, addReminder
    var id: Self { self }
}

struct HealthView: View {
    @StateObject private var viewModel = HealthViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if viewModel.pets.isEmpty {
                    emptyState
                } else {
                    content
                }
            }
            .navigationTitle("Health")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Log Weight") { viewModel.sheetMode = .addWeight; viewModel.isShowingSheet = true }
                        Button("Add Health Record") { viewModel.sheetMode = .addRecord; viewModel.isShowingSheet = true }
                        Button("Set Reminder") { viewModel.sheetMode = .addReminder; viewModel.isShowingSheet = true }
                    } label: {
                        Image(systemName: "plus")
                    }
                    .disabled(viewModel.selectedPet == nil)
                }
            }
            .sheet(isPresented: $viewModel.isShowingSheet) {
                if let pet = viewModel.selectedPet {
                    switch viewModel.sheetMode {
                    case .addWeight: AddWeightView(petId: pet.id)
                    case .addRecord: AddHealthRecordView(petId: pet.id)
                    case .addReminder: AddReminderView(petId: pet.id)
                    }
                }
            }
            .tint(.accentColor)
        }
    }
    
    private var content: some View {
        ScrollView {
            VStack(spacing: 24) {
                CustomPetPicker(selectedPet: $viewModel.selectedPet)
                    .padding(.vertical)
                
                weightChartSection
                remindersSection
                healthRecordsSection
            }
            .padding(.bottom)
        }
    }
    
    @ViewBuilder
    private var weightChartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weight Trend (kg)").font(.headline).padding(.horizontal)
            
            VStack(spacing: 16) {
                if viewModel.weightEntries.count < 2 {
                    Text("Add at least two weight entries to see a trend.")
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding()
                        .frame(maxWidth: .infinity, minHeight: 60)
                        .background(Color.elementBackground)
                        .cornerRadius(20)
                        .padding(.horizontal)
                } else {
                    Chart {
                        ForEach(viewModel.weightEntries) { entry in
                            LineMark(x: .value("Date", entry.date), y: .value("Weight", entry.weight))
                                .foregroundStyle(Color.accentColor)
                            PointMark(x: .value("Date", entry.date), y: .value("Weight", entry.weight))
                                .foregroundStyle(Color.accentColor)
                        }
                        
                        ForEach(viewModel.healthRecords.filter { $0.type == .symptom }) { record in
                            if let weightOnDate = findWeight(for: record.date) {
                                PointMark(x: .value("Date", record.date), y: .value("Weight", weightOnDate))
                                    .symbol(.diamond) // 👈 CORRECTED SYNTAX
                                    .symbolSize(CGSize(width: 10, height: 10))
                                    .foregroundStyle(.red)
                                    .annotation(position: .top) {
                                        Text(record.title)
                                            .font(.caption)
                                            .foregroundColor(.red)
                                            .padding(4)
                                            .background(Color.white.opacity(0.7))
                                            .cornerRadius(4)
                                    }
                            }
                        }
                    }
                    .chartYScale(domain: .automatic(includesZero: false))
                    .frame(height: 250)
                    .padding(.top)
                }
                
                if !viewModel.weightEntries.isEmpty {
                    Divider()
                    aiAnalysisSection
                }
            }
            .padding([.horizontal, .bottom])
            .background(Color.elementBackground)
            .cornerRadius(20)
            .padding(.horizontal)
        }
    }
    
    private func findWeight(for date: Date) -> Double? {
        let sortedEntries = viewModel.weightEntries.sorted { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }
        return sortedEntries.first?.weight
    }
    
    @ViewBuilder
    private var aiAnalysisSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                if viewModel.isAnalysisLoading {
                    HStack {
                        ProgressView()
                        Text("Analyzing...")
                            .foregroundColor(.secondaryText)
                    }
                } else if let analysis = viewModel.weightAnalysis {
                    Text("**Ideal Range:** \(analysis.idealWeightRange)")
                    Text("**Assessment:** \(analysis.assessment)")
                } else {
                    Text("Get an AI-powered analysis of your pet's current weight based on its breed and age.")
                }
            }
            .font(.caption)
            .foregroundColor(.secondaryText)
            
            Spacer()
            
            if !viewModel.isAnalysisLoading {
                Button {
                    Task { await viewModel.getWeightAnalysis() }
                } label: {
                    Image(systemName: "sparkles")
                        .font(.headline)
                }
                .tint(.accentColor)
            }
        }
    }
    
    @ViewBuilder
    private var remindersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Upcoming Reminders").font(.headline).padding(.horizontal)
            
            if viewModel.reminders.isEmpty {
                Text("No reminders set. Tap '+' to add one.")
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .background(Color.elementBackground)
                    .cornerRadius(20)
                    .padding(.horizontal)
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.reminders.prefix(3)) { reminder in
                        ReminderRow(reminder: reminder)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private var healthRecordsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Health Records").font(.headline).padding(.horizontal)
            
            if viewModel.healthRecords.isEmpty {
                Text("No records added yet. Tap '+' to add one.")
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .background(Color.elementBackground)
                    .cornerRadius(20)
                    .padding(.horizontal)
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.healthRecords.prefix(3)) { record in
                        HealthRecordRow(record: record)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var emptyState: some View {
        VStack {
            Spacer()
            Image(systemName: "heart.text.square")
                .font(.system(size: 80))
                .foregroundColor(.secondaryAccentColor)
            Text("Health Hub")
                .font(.title).fontWeight(.bold)
            Text("Add a pet on the 'AI Plan' tab to begin tracking their weight, symptoms, and medical records.")
                .font(.body)
                .foregroundColor(.secondaryText)
                .multilineTextAlignment(.center)
                .padding()
            Spacer()
        }
        .padding()
    }
}


// MARK: - Helper Views & Modifiers

struct ReminderRow: View {
    @ObservedRealmObject var reminder: Reminder
    
    var isOverdue: Bool {
        !reminder.isCompleted && reminder.date.startOfDay < Date().startOfDay
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Button {
                try? PersistenceService.shared.toggleReminderCompletion(reminder)
            } label: {
                Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(reminder.isCompleted ? .green : .secondaryText)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title)
                    .font(.headline)
                    .foregroundColor(.primaryText)
                    .strikethrough(reminder.isCompleted, color: .secondaryText)
                
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                    Text(reminder.date, style: .date)
                }
                .font(.subheadline)
                .foregroundColor(isOverdue ? .red : .secondaryText)
            }
            
            Spacer()
            
            Text(reminder.type.rawValue)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background((isOverdue ? Color.red : Color.accentColor).opacity(0.1))
                .foregroundColor(isOverdue ? .red : .accentColor)
                .cornerRadius(8)
        }
        .padding()
        .background(Color.elementBackground)
        .cornerRadius(16)
        .opacity(reminder.isCompleted ? 0.6 : 1.0)
        .animation(.default, value: reminder.isCompleted)
    }
}

struct HealthRecordRow: View {
    let record: HealthRecord
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: record.type.icon)
                .font(.title2)
                .foregroundColor(.accentColor)
                .frame(width: 40, height: 40)
                .background(Color.accentColor.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading) {
                Text(record.title)
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text(record.date, style: .date)
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondaryText.opacity(0.5))
        }
        .padding()
        .background(Color.elementBackground)
        .cornerRadius(16)
    }
}

// MARK: - Sheet Views

struct AddWeightView: View {
    let petId: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var weight: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("New Weight Entry")) {
                    TextField("Weight (kg)", text: $weight)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Log Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let weightDouble = Double(weight) {
                            try? PersistenceService.shared.logWeight(for: petId, weight: weightDouble)
                            dismiss()
                        }
                    }
                    .disabled(weight.isEmpty)
                }
            }
        }
        .tint(.accentColor)
    }
}

struct AddReminderView: View {
    let petId: UUID
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var type: ReminderType = .medication
    @State private var date = Date()
    @State private var repeatLogic: ReminderRepeatLogic = .never
    @State private var notes = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Reminder Details")) {
                    TextField("Title (e.g., Flea Treatment)", text: $title)
                    Picker("Type", selection: $type) {
                        ForEach(ReminderType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                }
                Section {
                    DatePicker("Date", selection: $date)
                    Picker("Repeat", selection: $repeatLogic) {
                        ForEach(ReminderRepeatLogic.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                }
                Section(header: Text("Notes")) {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("New Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        try? PersistenceService.shared.saveReminder(for: petId, title: title, type: type, date: date, repeatLogic: repeatLogic, notes: notes.isEmpty ? nil : notes)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
        .tint(.accentColor)
    }
}

struct AddHealthRecordView: View {
    let petId: UUID
    @Environment(\.dismiss) private var dismiss
    
    @State private var date = Date()
    @State private var type: HealthRecordType = .symptom
    @State private var title: String = ""
    @State private var notes: String = ""
    
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var documentData: Data?
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    Picker("Record Type", selection: $type) {
                        ForEach(HealthRecordType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                }
                Section(header: Text("Details")) {
                    TextField("Title (e.g., Annual Check-up, Sneezing)", text: $title)
                    if type == .document {
                        PhotosPicker("Select Document Photo", selection: $selectedPhotoItem, matching: .images)
                        if let docData = documentData, let image = UIImage(data: docData) {
                            Image(uiImage: image).resizable().scaledToFit().frame(height: 100)
                        }
                    }
                    TextEditor(text: $notes).frame(height: 100)
                }
            }
            .navigationTitle("New Health Record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        try? PersistenceService.shared.logHealthRecord(for: petId, date: date, type: type, title: title, notes: notes.isEmpty ? nil : notes)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
            .onChange(of: selectedPhotoItem) { newItem in
                Task {
                    documentData = try? await newItem?.loadTransferable(type: Data.self)
                }
            }
        }
        .tint(.accentColor)
    }
}

// MARK: - Date extension for isOverdue logic

extension Date {
    var startOfDay: Date {
        return Calendar.current.startOfDay(for: self)
    }
}
