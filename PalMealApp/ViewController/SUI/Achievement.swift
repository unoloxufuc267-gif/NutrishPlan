// MARK: - Achievement.swift

import Foundation
import SwiftUI

struct Achievement: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let iconName: String
    var isUnlocked: Bool
    
    var iconColor: Color {
        isUnlocked ? .accentColor : .secondaryText
    }
}
