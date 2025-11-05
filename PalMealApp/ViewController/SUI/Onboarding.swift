// MARK: - OnboardingView.swift

import SwiftUI

struct OnboardingPage: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let description: String
}

struct OnboardingView: View {
    
    @Binding var shouldShowOnboarding: Bool
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            imageName: "pawprint.fill",
            title: "Personalized Care\nfor Your Best Friend",
            description: "Every pet is unique. Provide details like breed, age, and activity level to create a tailored nutrition plan."
        ),
        OnboardingPage(
            imageName: "brain.head.profile",
            title: "AI-Powered\nNutrition Plans",
            description: "Our smart AI analyzes your pet's data to generate optimal meal schedules, portion sizes, and food recommendations."
        ),
        OnboardingPage(
            imageName: "chart.bar.xaxis.ascending",
            title: "Effortlessly Track\nTheir Health",
            description: "Log meals, water intake, weight, and symptoms. Visualize trends and share progress with your vet."
        )
    ]
    
    @State private var currentPageIndex = 0
    
    var body: some View {
        VStack {
            TabView(selection: $currentPageIndex) {
                ForEach(pages.indices, id: \.self) { index in
                    OnboardingPageView(page: pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentPageIndex)
            .transition(.slide)
            
            PageIndicator(numberOfPages: pages.count, currentPage: currentPageIndex)
                .padding(.vertical)
            
            if currentPageIndex == pages.count - 1 {
                getStartedButton
            } else {
                nextButton
            }
        }
        .background(Color.appBackground)
    }
    
    private var nextButton: some View {
        Button(action: {
            withAnimation {
                currentPageIndex += 1
            }
        }) {
            Text("Next")
                .fontWeight(.semibold)
                .foregroundColor(.accentColor)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.accentColor.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal, 40)
        }
        .padding(.bottom, 50)
    }
    
    private var getStartedButton: some View {
        Button(action: {
            shouldShowOnboarding = false
        }) {
            Text("Get Started")
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.accentColor)
                .cornerRadius(12)
                .padding(.horizontal, 40)
        }
        .padding(.bottom, 50)
        .transition(.scale.combined(with: .opacity))
    }
}


struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: page.imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
                .foregroundColor(.accentColor)
                .padding()
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primaryText)
                
                Text(page.description)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondaryText)
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .padding(.top, 100)
    }
}
