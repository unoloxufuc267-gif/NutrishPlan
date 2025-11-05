// MARK: - Pet.swift

import Foundation
import RealmSwift

enum PetType: String, CaseIterable, PersistableEnum {
    case dog = "Dog"
    case cat = "Cat"
}

enum ActivityLevel: String, CaseIterable, PersistableEnum {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    
    var displayName: String {
        return self.rawValue
    }
}

class Pet: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: UUID
    @Persisted var name: String
    @Persisted var breed: String
    @Persisted var birthday: Date
    @Persisted var weight: Double
    @Persisted var imageData: Data?
    
    @Persisted var type: PetType
    @Persisted var activityLevel: ActivityLevel
    
    @Persisted var allergies: String?
    @Persisted var favoriteFoods: String?
    @Persisted var notes: String?
    
    @Persisted var mealPlan: String?
    @Persisted var dailyCalorieGoal: Int?
    @Persisted var dailyWaterGoal: Int?
    @Persisted var mealPlanJSON: String?
    
    @Persisted var healthRecords: List<HealthRecord>
    @Persisted var feedingSchedules: List<FeedingSchedule>
    @Persisted var logEntries: List<LogEntry>
    @Persisted var weightEntries: List<WeightEntry>
    @Persisted var reminders: List<Reminder>
    
    
    
    var ageString: String {
        let components = Calendar.current.dateComponents([.year, .month], from: birthday, to: Date())
        if let years = components.year, years > 0 {
            return "\(years) year" + (years > 1 ? "s" : "")
        }
        if let months = components.month, months > 0 {
            return "\(months) month" + (months > 1 ? "s" : "")
        }
        return "Newborn"
    }
    
    convenience init(name: String, breed: String, birthday: Date, weight: Double, type: PetType, activityLevel: ActivityLevel) {
        self.init()
        self.id = UUID()
        self.name = name
        self.breed = breed
        self.birthday = birthday
        self.weight = weight
        self.type = type
        self.activityLevel = activityLevel
    }
}




class FeedingSchedule: EmbeddedObject, ObjectKeyIdentifiable {
    @Persisted var name: String // e.g., "Morning Meal"
    @Persisted var hour: Int
    @Persisted var minute: Int
    @Persisted var portionInGrams: Int
}


enum LogType: String, PersistableEnum {
    case food
    case water
    case activity
}

class LogEntry: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: UUID
    @Persisted var date: Date
    @Persisted var type: LogType
    @Persisted var amount: Double // grams for food, ml for water, minutes for activity
    @Persisted var notes: String?
    
    @Persisted(originProperty: "logEntries") var pet: LinkingObjects<Pet>
    
    convenience init(date: Date, type: LogType, amount: Double, notes: String? = nil) {
        self.init()
        self.id = UUID()
        self.date = date
        self.type = type
        self.amount = amount
        self.notes = notes
    }
}


class WeightEntry: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: UUID
    @Persisted var date: Date
    @Persisted var weight: Double // in kg
    
    @Persisted(originProperty: "weightEntries") var pet: LinkingObjects<Pet>
    
    convenience init(date: Date, weight: Double) {
        self.init()
        self.id = UUID()
        self.date = date
        self.weight = weight
    }
}


enum HealthRecordType: String, CaseIterable, PersistableEnum {
    case symptom = "Symptom"
    case vetVisit = "Veterinary Visit"
    case medication = "Medication Record"
    case document = "Document"
    
    var icon: String {
        switch self {
        case .symptom: return "exclamationmark.triangle.fill"
        case .vetVisit: return "cross.case.fill"
        case .medication: return "pills.fill"
        case .document: return "doc.text.fill"
        }
    }
}

class HealthRecord: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: UUID
    @Persisted var date: Date
    @Persisted var type: HealthRecordType
    @Persisted var title: String
    @Persisted var notes: String?
    
    @Persisted var documentData: Data?
    
    @Persisted(originProperty: "healthRecords") var pet: LinkingObjects<Pet>
    
    convenience init(date: Date, type: HealthRecordType, title: String, notes: String? = nil, documentData: Data? = nil) {
        self.init()
        self.id = UUID()
        self.date = date
        self.type = type
        self.title = title
        self.notes = notes
        self.documentData = documentData
    }
}


enum ReminderType: String, CaseIterable, PersistableEnum {
    case medication = "Medication"
    case procedure = "Procedure"
    case vetVisit = "Vet Visit"
}

enum ReminderRepeatLogic: String, CaseIterable, PersistableEnum {
    case never = "Never"
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
}

class Reminder: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: UUID
    @Persisted var title: String
    @Persisted var type: ReminderType
    @Persisted var date: Date
    @Persisted var repeatLogic: ReminderRepeatLogic
    @Persisted var notes: String?
    @Persisted var isCompleted: Bool = false
    
    @Persisted(originProperty: "reminders") var pet: LinkingObjects<Pet>
}
