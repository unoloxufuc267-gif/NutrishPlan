// MARK: - PersistenceService.swift

import Foundation
import RealmSwift

class PersistenceService {
    
    static let shared = PersistenceService()
    private var realm: Realm
    
    private init() {
        do {
            let config = Realm.Configuration(deleteRealmIfMigrationNeeded: true)
            realm = try Realm(configuration: config)
        } catch {
            fatalError("Failed to initialize Realm: \(error)")
        }
    }
    
    // MARK: - Pet Management
    
    func fetchPets() -> Results<Pet> {
        return realm.objects(Pet.self).sorted(byKeyPath: "name")
    }
    
    func savePet(
        id: UUID? = nil,
        name: String,
        breed: String,
        birthday: Date,
        weight: Double,
        type: PetType,
        activityLevel: ActivityLevel,
        imageData: Data?,
        allergies: String?,
        favoriteFoods: String?,
        notes: String?
    ) throws {
        try realm.write {
            let petToSave: Pet
            if let id = id, let existingPet = realm.object(ofType: Pet.self, forPrimaryKey: id) {
                petToSave = existingPet
            } else {
                petToSave = Pet()
                petToSave.id = UUID()
                realm.add(petToSave)
            }
            
            petToSave.name = name
            petToSave.breed = breed
            petToSave.birthday = birthday
            petToSave.weight = weight
            petToSave.type = type
            petToSave.activityLevel = activityLevel
            petToSave.imageData = imageData
            petToSave.allergies = allergies
            petToSave.favoriteFoods = favoriteFoods
            petToSave.notes = notes
        }
    }
    
    func deletePet(_ pet: Pet) throws {
        try realm.write {
            realm.delete(pet)
        }
    }
    
    // MARK: - AI Plan
    
    func updateMealPlan(for petId: UUID, response: AIPlanResponse) throws {
        guard let petToUpdate = realm.object(ofType: Pet.self, forPrimaryKey: petId) else { return }

        let encoder = JSONEncoder()
        let jsonData = try? encoder.encode(response)
        let jsonString = jsonData.flatMap { String(data: $0, encoding: .utf8) }

        let newSchedules = response.schedule.map { item -> FeedingSchedule in
            let schedule = FeedingSchedule()
            let timeComponents = item.time.split(separator: ":").compactMap { Int($0) }
            if timeComponents.count == 2 {
                schedule.hour = timeComponents[0]
                schedule.minute = timeComponents[1]
            }
            schedule.name = item.name
            schedule.portionInGrams = item.portionInGrams
            return schedule
        }

        try realm.write {
            petToUpdate.mealPlanJSON = jsonString
            petToUpdate.feedingSchedules.removeAll()
            petToUpdate.feedingSchedules.append(objectsIn: newSchedules)
        }

        let notificationData = NotificationSchedulerData(
            petId: petToUpdate.id.uuidString,
            petName: petToUpdate.name,
            schedules: newSchedules.map { (name: $0.name, hour: $0.hour, minute: $0.minute, portion: $0.portionInGrams) }
        )

        GamificationService.shared.unlockAchievement(withId: "plan_generated")
        NotificationService.shared.scheduleFeedingNotifications(with: notificationData)
    }
    
    // MARK: - Logging
    
    func logEvent(for petId: UUID, type: LogType, amount: Double) throws {
        guard let pet = realm.object(ofType: Pet.self, forPrimaryKey: petId) else { return }
        let newLog = LogEntry(date: Date(), type: type, amount: amount)
        try realm.write {
            pet.logEntries.append(newLog)
        }
        GamificationService.shared.updateStreak()
    }
    
    func fetchLogEntries(for petId: UUID, on date: Date) -> Results<LogEntry>? {
        guard let pet = realm.object(ofType: Pet.self, forPrimaryKey: petId) else { return nil }
        
        let calendar = Calendar.current
        let startDate = calendar.startOfDay(for: date)
        let endDate = calendar.date(byAdding: .day, value: 1, to: startDate)!
        
        return pet.logEntries.filter("date >= %@ AND date < %@", startDate, endDate)
    }
    
    // MARK: - Health Data
    
    func logWeight(for petId: UUID, weight: Double, date: Date = Date()) throws {
        guard let pet = realm.object(ofType: Pet.self, forPrimaryKey: petId) else { return }
        let newWeightEntry = WeightEntry(date: date, weight: weight)
        try realm.write {
            pet.weightEntries.append(newWeightEntry)
        }
        GamificationService.shared.updateStreak()
        GamificationService.shared.unlockAchievement(withId: "first_weight_log")
    }
    
    func fetchWeightEntries(for petId: UUID) -> Results<WeightEntry>? {
        guard let pet = realm.object(ofType: Pet.self, forPrimaryKey: petId) else { return nil }
        return pet.weightEntries.sorted(byKeyPath: "date", ascending: true)
    }
    
    func logHealthRecord(for petId: UUID, date: Date, type: HealthRecordType, title: String, notes: String?) throws {
        guard let pet = realm.object(ofType: Pet.self, forPrimaryKey: petId) else { return }
        let newRecord = HealthRecord(date: date, type: type, title: title, notes: notes)
        try realm.write {
            pet.healthRecords.append(newRecord)
        }
    }
    
    func fetchHealthRecords(for petId: UUID) -> Results<HealthRecord>? {
        guard let pet = realm.object(ofType: Pet.self, forPrimaryKey: petId) else { return nil }
        return pet.healthRecords.sorted(byKeyPath: "date", ascending: false)
    }
    
    // MARK: - Reminders
    
    func saveReminder(for petId: UUID, id: UUID? = nil, title: String, type: ReminderType, date: Date, repeatLogic: ReminderRepeatLogic, notes: String?) throws {
        guard let pet = realm.object(ofType: Pet.self, forPrimaryKey: petId) else { return }
        try realm.write {
            let reminderToSave: Reminder
            if let id = id, let existingReminder = realm.object(ofType: Reminder.self, forPrimaryKey: id) {
                reminderToSave = existingReminder
            } else {
                reminderToSave = Reminder()
                reminderToSave.id = UUID()
                pet.reminders.append(reminderToSave)
            }
            
            reminderToSave.title = title
            reminderToSave.type = type
            reminderToSave.date = date
            reminderToSave.repeatLogic = repeatLogic
            reminderToSave.notes = notes
        }
    }
    
    func toggleReminderCompletion(_ reminder: Reminder) throws {
        // First, thaw the object to get a live, mutable version of it.
        guard let liveReminder = reminder.thaw(), !liveReminder.isInvalidated else {
            // The object was deleted or doesn't exist in this Realm.
            return
        }
        
        try realm.write {
            liveReminder.isCompleted.toggle()
        }
    }

    func fetchReminders(for petId: UUID) -> Results<Reminder>? {
        guard let pet = realm.object(ofType: Pet.self, forPrimaryKey: petId) else { return nil }
        return pet.reminders.sorted(byKeyPath: "date", ascending: true)
    }
}
