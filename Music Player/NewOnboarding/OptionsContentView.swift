//
//  OptionsContentView.swift
//  Music Player
//
//  Created by Marberx Technologies on 04/12/25.
//

import SwiftUI
import UIKit

// MARK: - Options Content View (Handles ALL question pages)
struct OptionsContentView: View {
    @State private var currentPage = 0
    @State private var selectedAnswers: [Int: String] = [:]
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
    
    var isIPad: Bool {
        horizontalSizeClass == .regular && verticalSizeClass == .regular
    }
    
    let questionPages: [OnboardingPage] = [
        OnboardingPage(
            title: "What do you want from\nyour music?",
            subtitle: nil,
            options: ["Better focus", "Stress relief", "High-bass feel", "Personalized experience"],
            buttonTitle: "Next →",
            showsSkip: true,
            centerImage: nil
        ),
        OnboardingPage(
            title: "What's Your\nListening Mood?",
            subtitle: nil,
            options: ["Deep focus", "Night Drive", "Creative Flow", "Workout Boost"],
            buttonTitle: "Let's Keep Going",
            showsSkip: false,
            centerImage: nil
        )
    ]
    
    var selectedOption: String? {
        selectedAnswers[currentPage]
    }
    
    var isAnswerSelected: Bool {
        selectedAnswers[currentPage] != nil
    }
    
    var body: some View {
        ZStack {
            // Background
            AppColor(hex: "01040A")
                .ignoresSafeArea()
            
            // Pink circles
            PinkCircles()
            
            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Spacer()
                    if questionPages[currentPage].showsSkip {
                        Button("Skip") {
                            handleSkip()
                        }
                        .foregroundColor(.white.opacity(0.7))
                        .font(.system(size: 14, weight: .semibold))
                    }
                }
                .padding(.horizontal, 25)
                .padding(.top, 50)
                
                Spacer()
                
                // Content
                VStack(spacing: isIPad ? 32 : 20) {
                    Text(questionPages[currentPage].title)
                        .font(.system(size: isIPad ? 40 : 26, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, isIPad ? 60 : 32)
                    
                    VStack(spacing: isIPad ? 20 : 14) {
                        ForEach(questionPages[currentPage].options, id: \.self) { option in
                            OptionButton(
                                title: option,
                                isSelected: selectedOption == option,
                                isIPad: isIPad,
                                onTap: {
                                    selectedAnswers[currentPage] = option
                                }
                            )
                        }
                    }
                    .padding(.horizontal, isIPad ? 80 : 32)
                }
                
                Spacer()
                
                // Bottom button
                Button {
                    if isAnswerSelected {
                        goNext()
                    }
                } label: {
                    Text(questionPages[currentPage].buttonTitle)
                        .font(.system(size: isIPad ? 24 : 17, weight: .semibold))
                        .foregroundColor(isAnswerSelected ? .white : .white.opacity(0.5))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, isIPad ? 20 : 14)
                        .background(
                            LinearGradient(
                                colors: isAnswerSelected ?
                                    [AppColor(hex: "DC3871"), AppColor(hex: "DC3871").opacity(0.75)] :
                                    [AppColor(hex: "DC3871").opacity(0.4), AppColor(hex: "DC3871").opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(isIPad ? 12 : 8)
                        .shadow(color: isAnswerSelected ? AppColor(hex: "DC3871").opacity(0.5) : AppColor(hex: "DC3871").opacity(0.2), radius: 12, y: 6)
                }
                .disabled(!isAnswerSelected)
                .padding(.horizontal, 40)
                .padding(.bottom, 32)
            }
        }
        .ignoresSafeArea()
    }
    
    func goNext() {
        if currentPage < questionPages.count - 1 {
            withAnimation {
                currentPage += 1
            }
        } else {
            // All questions done, navigate to ImageContentView
            navigateToImageContent()
        }
    }
    
    func handleSkip() {
        // Skip to image pages
        navigateToImageContent()
    }
    
    func navigateToImageContent() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            
            let imageView = ImageContentView()
            let hostingController = UIHostingController(rootView: imageView)
            hostingController.modalPresentationStyle = .fullScreen
            
            window.rootViewController = hostingController
            window.makeKeyAndVisible()
        }
    }
}

// MARK: - Pink Circles
struct PinkCircles: View {
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
    
    var isIPad: Bool {
        horizontalSizeClass == .regular && verticalSizeClass == .regular
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                
                // Top-right circle - expand outward (more off-screen)
                Circle()
                    .fill(AppColor(hex: "DC3871").opacity(0.5))
                    .frame(width: isIPad ? 400 : 320, height: isIPad ? 400 : 320)
                    .blur(radius: isIPad ? 90 : 90)
                    .offset(x: 180, y: -200)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                
                // Bottom-left circle - expand outward (more off-screen)
                Circle()
                    .fill(AppColor(hex: "DC3871").opacity(0.5))
                    .frame(width: isIPad ? 400 : 320, height: isIPad ? 400 : 320)
                    .blur(radius: isIPad ? 90 : 90)
                    .offset(x: -180, y: 200)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Option Button
struct OptionButton: View {
    let title: String
    let isSelected: Bool
    var isIPad: Bool = false
    let onTap: () -> Void
    
    var body: some View {
        Button {
            onTap()
        } label: {
            Text(title)
                .font(.system(size: isIPad ? 24 : 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, isIPad ? 20 : 14)
                .background(
                    RoundedRectangle(cornerRadius: isIPad ? 18 : 14)
                        .fill(isSelected ? SwiftUI.Color.white.opacity(0.18) : SwiftUI.Color.white.opacity(0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: isIPad ? 18 : 14)
                        .stroke(isSelected ? AppColor(hex: "DC3871") : SwiftUI.Color.white.opacity(0.18), lineWidth: isIPad ? 2 : 1)
                )
        }
    }
}

// MARK: - Previews
#Preview("Question Page") {
    OptionsContentView()
        .preferredColorScheme(.dark)
}
