// MARK: - RootView.swift

import SwiftUI

struct RootView: View {
    @AppStorage("shouldShowOnboarding") private var shouldShowOnboarding: Bool = true
    
    init() {
            NotificationService.shared.requestAuthorization()
        }
    
    var body: some View {
        MainTabView()
            .fullScreenCover(isPresented: $shouldShowOnboarding) {
                OnboardingView(shouldShowOnboarding: $shouldShowOnboarding)
            }
    }
}
