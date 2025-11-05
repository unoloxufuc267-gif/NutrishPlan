// MARK: - AchievementsView.swift

import SwiftUI

class AchievementsViewModel: ObservableObject {
    @Published var achievements: [Achievement]
    
    init() {
        self.achievements = GamificationService.shared.allAchievements
    }
}

struct AchievementsView: View {
    @StateObject private var viewModel = AchievementsViewModel()
    
    var body: some View {
        List(viewModel.achievements) { achievement in
            HStack(spacing: 16) {
                Image(systemName: achievement.iconName)
                    .font(.largeTitle)
                    .foregroundColor(achievement.iconColor)
                    .frame(width: 50)
                
                VStack(alignment: .leading) {
                    Text(achievement.title)
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    Text(achievement.description)
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                }
            }
            .padding(.vertical, 8)
            .opacity(achievement.isUnlocked ? 1.0 : 0.5)
        }
        .navigationTitle("Achievements")
        .listStyle(InsetGroupedListStyle())
        .background(Color.appBackground.ignoresSafeArea())
        .onAppear {
            viewModel.achievements = GamificationService.shared.allAchievements
        }
    }
}
