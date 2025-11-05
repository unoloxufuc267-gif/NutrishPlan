//
//
//import SwiftUI
//import RealmSwift
//
//@MainActor
//class LogViewModel: ObservableObject {
//    @ObservedResults(Pet.self, sortDescriptor: SortDescriptor(keyPath: "name", ascending: true)) var pets
//    @Published var selectedPet: Pet? {
//        didSet {
//            loadAllEntriesForPet()
//        }
//    }
//    
//    @Published var selectedDate: Date = Date() {
//        didSet {
//            filterEntriesForSelectedDate()
//        }
//    }
//    
//    @Published var entriesForSelectedDate: [LogEntry] = []
//    @Published var datesWithEntries: Set<Date> = []
//    
//    private var allEntriesToken: NotificationToken?
//    private var allEntriesForPet: Results<LogEntry>?
//    
//    init() {
//        // Use async task to ensure pets are loaded before selecting
//        Task { @MainActor in
//            if let firstPet = pets.first {
//                selectedPet = firstPet
//            } else {
//                loadAllEntriesForPet()
//            }
//        }
//    }
//    
//    private func loadAllEntriesForPet() {
//        allEntriesToken?.invalidate()
//        allEntriesForPet = nil
//        
//        guard let petId = selectedPet?.id else {
//            self.datesWithEntries = []
//            self.filterEntriesForSelectedDate()
//            return
//        }
//        
//        // Correct way: Fetch a live Realm instance and query using the ID.
//        // We can't use `pet.realm` because `pet` might be frozen.
//        guard let realm = try? Realm() else { return }
//        
//        let results = realm.objects(LogEntry.self).filter("ANY pet.id == %@", petId)
//        self.allEntriesForPet = results
//        
//        allEntriesToken = results.observe { [weak self] _ in
//            self?.updateDatesWithEntries()
//            self?.filterEntriesForSelectedDate()
//        }
//        
//        updateDatesWithEntries()
//        filterEntriesForSelectedDate()
//    }
//    
//    private func updateDatesWithEntries() {
//        guard let entries = allEntriesForPet else {
//            self.datesWithEntries = []
//            return
//        }
//        self.datesWithEntries = Set(entries.map { Calendar.current.startOfDay(for: $0.date) })
//    }
//    
//    private func filterEntriesForSelectedDate() {
//        guard let entries = allEntriesForPet else {
//            self.entriesForSelectedDate = []
//            return
//        }
//        self.entriesForSelectedDate = entries.filter {
//            Calendar.current.isDate($0.date, inSameDayAs: self.selectedDate)
//        }.sorted(by: { $0.date > $1.date }) // Sort to show latest first
//    }
//    
//    deinit {
//        allEntriesToken?.invalidate()
//    }
//}
//
//
//struct LogView: View {
//    @StateObject private var viewModel = LogViewModel()
//    
//    var body: some View {
//        NavigationView {
//            ZStack {
//                Color.appBackground.ignoresSafeArea()
//                ScrollView {
//                    VStack(spacing: 20) {
//                        if !viewModel.pets.isEmpty {
//                            CustomPetPicker(selectedPet: $viewModel.selectedPet)
//                                .padding(.top)
//                        }
//                        
//                        CalendarView(
//                            selectedDate: $viewModel.selectedDate,
//                            datesWithEntries: viewModel.datesWithEntries
//                        )
//                        
//                        logListView
//                        
//                        
//                    }
//                }
//            }
//            .navigationTitle("Log Calendar")
//        }
//    }
//    
//    @ViewBuilder
//    private var logListView: some View {
//        VStack(alignment: .leading) {
//            Text("Entries for \(viewModel.selectedDate, style: .date)")
//                .font(.headline)
//                .padding(.horizontal)
//            
//            if viewModel.entriesForSelectedDate.isEmpty {
//                                Text("No entries for this day.")
//                                    .font(.subheadline)
//                                    .foregroundColor(.secondaryText)
//                                    .multilineTextAlignment(.center)
//                                    .padding()
//                                    .frame(maxWidth: .infinity, minHeight: 60)
//                                    .background(Color.elementBackground)
//                                    .cornerRadius(20)
//                                    .padding(.horizontal)
//            } else {
//                List {
//                    ForEach(viewModel.entriesForSelectedDate) { entry in
//                        LogEntryRowView(entry: entry)
//                            .listRowSeparator(.hidden)
//                            .listRowInsets(EdgeInsets())
//                            .padding(.vertical, 8)
//                            .listRowBackground(Color.appBackground)
//                    }
//                }
//                .listStyle(.plain)
//                .background(Color.appBackground)
//            }
//        }
//    }
//}


// MARK: - LogView.swift

import SwiftUI
import RealmSwift

@MainActor
class LogViewModel: ObservableObject {
    @ObservedResults(Pet.self, sortDescriptor: SortDescriptor(keyPath: "name", ascending: true)) var pets
    @Published var selectedPet: Pet? {
        didSet {
            loadAllEntriesForPet()
        }
    }
    
    @Published var selectedDate: Date = Date() {
        didSet {
            filterEntriesForSelectedDate()
        }
    }
    
    @Published var entriesForSelectedDate: [LogEntry] = []
    @Published var datesWithEntries: Set<Date> = []
    
    private var allEntriesToken: NotificationToken?
    private var allEntriesForPet: Results<LogEntry>?
    private var petNotificationToken: NotificationToken?
    
    init() {
        petNotificationToken = pets.observe { [weak self] _ in
            guard let self = self else { return }
            
            if self.selectedPet == nil, let firstPet = self.pets.first {
                self.selectedPet = firstPet
            }
            else if let selectedPet = self.selectedPet, !self.pets.contains(where: { $0.id == selectedPet.id }) {
                self.selectedPet = self.pets.first
            }
        }
    }
    
    private func loadAllEntriesForPet() {
        allEntriesToken?.invalidate()
        allEntriesForPet = nil
        
        guard let petId = selectedPet?.id else {
            self.datesWithEntries = []
            self.filterEntriesForSelectedDate()
            return
        }
        
        guard let realm = try? Realm() else { return }
        
        let results = realm.objects(LogEntry.self).filter("ANY pet.id == %@", petId)
        self.allEntriesForPet = results
        
        allEntriesToken = results.observe { [weak self] _ in
            self?.updateDatesWithEntries()
            self?.filterEntriesForSelectedDate()
        }
        
        updateDatesWithEntries()
        filterEntriesForSelectedDate()
    }
    
    private func updateDatesWithEntries() {
        guard let entries = allEntriesForPet else {
            self.datesWithEntries = []
            return
        }
        self.datesWithEntries = Set(entries.map { Calendar.current.startOfDay(for: $0.date) })
    }
    
    private func filterEntriesForSelectedDate() {
        guard let entries = allEntriesForPet else {
            self.entriesForSelectedDate = []
            return
        }
        self.entriesForSelectedDate = entries.filter {
            Calendar.current.isDate($0.date, inSameDayAs: self.selectedDate)
        }.sorted(by: { $0.date > $1.date })
    }
    
    deinit {
        allEntriesToken?.invalidate()
        petNotificationToken?.invalidate()
    }
}


struct LogView: View {
    @StateObject private var viewModel = LogViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        if !viewModel.pets.isEmpty {
                            CustomPetPicker(selectedPet: $viewModel.selectedPet)
                                .padding(.top)
                        }
                        
                        CalendarView(
                            selectedDate: $viewModel.selectedDate,
                            datesWithEntries: viewModel.datesWithEntries
                        )
                        
                        logListView
                            .padding(.bottom, 150)
                    }
                }
            }
            .navigationTitle("Log Calendar")
        }
    }
    
    @ViewBuilder
    private var logListView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Entries for \(viewModel.selectedDate, style: .date)")
                .font(.headline)
                .padding(.horizontal)
            
            if viewModel.entriesForSelectedDate.isEmpty {
                Text("No entries for this day.")
                    .font(.subheadline)
                                                        .foregroundColor(.secondaryText)
                                                        .multilineTextAlignment(.center)
                                                        .padding()
                                                        .frame(maxWidth: .infinity, minHeight: 60)
                                                        .background(Color.elementBackground)
                                                        .cornerRadius(20)
                                                        .padding(.horizontal)
            } else {
                // The key change: Replace List with VStack
                VStack(spacing: 12) {
                    ForEach(viewModel.entriesForSelectedDate) { entry in
                        LogEntryRowView(entry: entry)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
