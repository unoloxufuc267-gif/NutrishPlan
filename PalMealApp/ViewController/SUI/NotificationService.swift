// MARK: - NotificationService.swift

import UserNotifications

struct NotificationSchedulerData {
    let petId: String
    let petName: String
    let schedules: [(name: String, hour: Int, minute: Int, portion: Int)]
}

class NotificationService {
    static let shared = NotificationService()
    
    private init() {}
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted.")
            } else if let error = error {
                print(error.localizedDescription)
            }
        }
    }
    
    func scheduleFeedingNotifications(with data: NotificationSchedulerData) {
        let center = UNUserNotificationCenter.current()
        removeAllNotifications(forPetId: data.petId)
        
        for schedule in data.schedules {
            let content = UNMutableNotificationContent()
            content.title = "Time to eat! 🍽️"
            content.body = "It's time for \(data.petName)'s \(schedule.name.lowercased()). Portion: \(schedule.portion)g."
            content.sound = .default
            
            var dateComponents = DateComponents()
            dateComponents.hour = schedule.hour
            dateComponents.minute = schedule.minute
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            
            let requestIdentifier = "feeding-\(data.petId)-\(schedule.hour):\(schedule.minute)"
            let request = UNNotificationRequest(identifier: requestIdentifier, content: content, trigger: trigger)
            
            center.add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error)")
                } else {
                    print("Scheduled notification for \(data.petName) at \(schedule.hour):\(schedule.minute)")
                }
            }
        }
    }
    
    private func removeAllNotifications(forPetId petId: String) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let identifiersToRemove = requests.map { $0.identifier }.filter { $0.contains("feeding-\(petId)") }
            if !identifiersToRemove.isEmpty {
                center.removePendingNotificationRequests(withIdentifiers: identifiersToRemove)
                print("Removed \(identifiersToRemove.count) old notifications for pet ID \(petId).")
            }
        }
    }
}
