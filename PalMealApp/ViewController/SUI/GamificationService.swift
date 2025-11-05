// MARK: - GamificationService.swift

import Foundation

class GamificationService {
    
    static let shared = GamificationService()
    private let userDefaults = UserDefaults.standard
    
    private let streakKey = "currentStreak"
    private let lastLogDateKey = "lastLogDate"
    private let achievementsKey = "unlockedAchievements"
    
    private(set) var allAchievements: [Achievement] = [
        Achievement(id: "first_log", title: "Getting Started", description: "Log your pet's first activity.", iconName: "star.fill", isUnlocked: false),
        Achievement(id: "plan_generated", title: "AI Powered", description: "Generate an AI meal plan.", iconName: "brain.head.profile", isUnlocked: false),
        Achievement(id: "first_weight_log", title: "Health Tracker", description: "Log your pet's weight for the first time.", iconName: "scalemass.fill", isUnlocked: false),
        Achievement(id: "streak_3", title: "On a Roll", description: "Maintain a 3-day streak.", iconName: "flame.fill", isUnlocked: false),
        Achievement(id: "streak_7", title: "Committed Owner", description: "Maintain a 7-day streak.", iconName: "crown.fill", isUnlocked: false),
        Achievement(id: "streak_14", title: "Superstar", description: "Maintain a 14-day streak.", iconName: "sparkles", isUnlocked: false),
        Achievement(id: "add_photo", title: "Photogenic Pet", description: "Add a photo to your pet's profile.", iconName: "camera.fill", isUnlocked: false),
        Achievement(id: "add_note", title: "Attentive Owner", description: "Add a note to a log entry.", iconName: "note.text", isUnlocked: false),
        Achievement(id: "five_logs", title: "Diligent Logger", description: "Make 5 log entries in one day.", iconName: "list.bullet.clipboard.fill", isUnlocked: false),
        Achievement(id: "share_app", title: "Social Animal", description: "Share the app with a friend.", iconName: "square.and.arrow.up.fill", isUnlocked: false)
    ]
    
    private init() {
        loadAchievements()
    }
    
    // MARK: - Streak Logic
    
    func getCurrentStreak() -> Int {
        return userDefaults.integer(forKey: streakKey)
    }
    
    func updateStreak() {
        let today = Calendar.current.startOfDay(for: Date())
        
        guard let lastDateData = userDefaults.object(forKey: lastLogDateKey) as? Date else {
            userDefaults.set(1, forKey: streakKey)
            userDefaults.set(today, forKey: lastLogDateKey)
            unlockAchievement(withId: "first_log")
            return
        }
        
        let lastDate = Calendar.current.startOfDay(for: lastDateData)
        
        if lastDate == today {
            return
        }
        
        if let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today), lastDate == yesterday {
            let currentStreak = userDefaults.integer(forKey: streakKey) + 1
            userDefaults.set(currentStreak, forKey: streakKey)
        } else {
            userDefaults.set(1, forKey: streakKey)
        }
        
        userDefaults.set(today, forKey: lastLogDateKey)
        checkStreakAchievements()
    }
    
    // MARK: - Achievement Logic
    
    func unlockAchievement(withId id: String) {
        if let index = allAchievements.firstIndex(where: { $0.id == id && !$0.isUnlocked }) {
            allAchievements[index].isUnlocked = true
            saveAchievements()
            print("Unlocked achievement: \(allAchievements[index].title)")
        }
    }
    
    private func checkStreakAchievements() {
        let streak = getCurrentStreak()
        if streak >= 3 {
            unlockAchievement(withId: "streak_3")
        }
        if streak >= 7 {
            unlockAchievement(withId: "streak_7")
        }
        if streak >= 14 {
            unlockAchievement(withId: "streak_14")
        }
    }
    
    private func saveAchievements() {
        if let data = try? JSONEncoder().encode(allAchievements) {
            userDefaults.set(data, forKey: achievementsKey)
        }
    }
    
    private func loadAchievements() {
        if let data = userDefaults.data(forKey: achievementsKey),
           let savedAchievements = try? JSONDecoder().decode([Achievement].self, from: data) {
            self.allAchievements = savedAchievements
        }
    }
}
