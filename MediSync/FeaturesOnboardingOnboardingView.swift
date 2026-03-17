//
//  OnboardingView.swift
//  MedSync Pro - Features/Onboarding
//
//  Created by MedSync Team on 15/03/26.
//

import SwiftUI

// MARK: - Onboarding View

struct OnboardingView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @State private var currentPage = 0
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Track Your Health",
            description: "Monitor your vitals, activity, and overall health with real-time data from HealthKit",
            imageName: "heart.text.square.fill",
            color: .red
        ),
        OnboardingPage(
            title: "Consult Doctors",
            description: "Connect with healthcare professionals via video, chat, or in-person appointments",
            imageName: "stethoscope",
            color: .blue
        ),
        OnboardingPage(
            title: "AI Symptom Check",
            description: "Get instant insights about your symptoms powered by advanced machine learning",
            imageName: "brain.head.profile",
            color: .purple
        )
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Skip button
            HStack {
                Spacer()
                Button("Skip") {
                    completeOnboarding()
                }
                .foregroundColor(DSColors.textSecondary)
                .padding()
            }
            
            // Page content
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    OnboardingPageView(page: pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            
            // Bottom buttons
            VStack(spacing: 16) {
                if currentPage == pages.count - 1 {
                    Button {
                        completeOnboarding()
                    } label: {
                        Text("Get Started")
                            .font(DSFonts.titleMedium)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(DSColors.primary)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                } else {
                    Button {
                        withAnimation {
                            currentPage += 1
                        }
                    } label: {
                        Text("Next")
                            .font(DSFonts.titleMedium)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(DSColors.primary)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.bottom, 32)
        }
        .background(DSColors.background)
    }
    
    private func completeOnboarding() {
        withAnimation {
            coordinator.completeOnboarding()
        }
    }
}

// MARK: - Onboarding Page View

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Icon
            Image(systemName: page.imageName)
                .font(.system(size: 120))
                .foregroundColor(page.color)
                .padding()
            
            // Title
            Text(page.title)
                .font(DSFonts.headlineLarge)
                .foregroundColor(DSColors.text)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            // Description
            Text(page.description)
                .font(DSFonts.bodyLarge)
                .foregroundColor(DSColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Spacer()
        }
    }
}

// MARK: - Onboarding Page Model

struct OnboardingPage {
    let title: String
    let description: String
    let imageName: String
    let color: Color
}

// MARK: - Preview

#Preview {
    OnboardingView()
        .environmentObject(AppCoordinator())
}
