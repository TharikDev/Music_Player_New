//
//  ImageContentView.swift
//  Music Player
//
//  Created by Marberx Technologies on 04/12/25.
//

import SwiftUI
import UIKit

// MARK: - Image Content View (Handles ALL image pages)
struct ImageContentView: View {
    @State private var currentPage = 0
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
    
    var isIPad: Bool {
        horizontalSizeClass == .regular && verticalSizeClass == .regular
    }
    
    // Get device-specific image height for .scaledToFill without cropping
    var imageHeight: CGFloat {
        let screenHeight = UIScreen.main.bounds.height
        let screenWidth = UIScreen.main.bounds.width
        
        // Using .scaledToFill - heights adjusted to prevent cropping important content
        if isIPad {
            return min(screenHeight * 0.35, 350) // Use percentage for better responsiveness
        } else if screenHeight <= 667 { // iPhone SE, 8, 7, 6
            return screenHeight * 0.30 // 30% of screen
        } else if screenHeight <= 736 { // iPhone 8 Plus
            return screenHeight * 0.32
        } else if screenHeight <= 812 { // iPhone X, 11 Pro, 12 mini
            return screenHeight * 0.33
        } else if screenHeight <= 844 { // iPhone 12, 12 Pro
            return screenHeight * 0.34
        } else { // iPhone 12 Pro Max and larger
            return screenHeight * 0.35
        }
    }
    
    let imagePages: [OnboardingPage] = [
        OnboardingPage(
            title: "Turn Your Music Into a\nPowerful Experience",
            subtitle: "Feel the bass, enhance the volume, and remove the limits from your favourite music.",
            options: [],
            buttonTitle: "Feel the Difference",
            showsSkip: false,
            centerImage: "wave_image"
        ),
        OnboardingPage(
            title: "Trusted by 50,000+\nMusic Lovers",
            subtitle: "Users love the powerful sound and personal control this app adds to their music.",
            options: [],
            buttonTitle: "Upgrade My Sound",
            showsSkip: false,
            centerImage: "badge_image"
        ),
        OnboardingPage(
            title: "Your Sound Upgrade\nis Ready!",
            subtitle: "Start now to unlock a deeper, more powerful way to enjoy your music.",
            options: [],
            buttonTitle: "Let's Go →",
            showsSkip: false,
            centerImage: "speakers_image"
        )
    ]
    
    var body: some View {
        ZStack {
            // Background
            AppColor(hex: "01040A")
                .ignoresSafeArea()
            
            // Background image
            GeometryReader { geometry in
                Image("tall_card_bg")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width)
                    .clipped()
                    .edgesIgnoringSafeArea(.horizontal)
            }
            
            VStack(spacing: 0) {
                // Top spacing
                Spacer()
                    .frame(height: 50)
                
                Spacer()
                
                VStack(spacing: 0) {
                    // Title
                    Text(imagePages[currentPage].title)
                        .font(.system(size: isIPad ? 36 : 28, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, isIPad ? 60 : 32)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    // Space between title and image
                    Spacer()
                        .frame(height: isIPad ? 40 : 30)
                    
                    // Image - EDGE-TO-EDGE with .scaledToFill
                    if let centerImage = imagePages[currentPage].centerImage {
                        GeometryReader { geo in
                            Image(centerImage)
                                .resizable()
                                .scaledToFill() // Using FILL as requested
                                .frame(width: geo.size.width, height: imageHeight)
                                .clipped()
                                .position(x: geo.size.width / 2, y: geo.size.height / 2)
                        }
                        .frame(height: imageHeight)
                    }
                    
                    // Space between image and subtitle
                    Spacer()
                        .frame(height: isIPad ? 40 : 30)
                    
                    // Subtitle
                    if let subtitle = imagePages[currentPage].subtitle {
                        Text(subtitle)
                            .font(.system(size: isIPad ? 20 : 16))
                            .foregroundColor(.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, isIPad ? 60 : 36)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                
                Spacer()
                
                // Bottom button
                Button {
                    goNext()
                } label: {
                    Text(imagePages[currentPage].buttonTitle)
                        .font(.system(size: isIPad ? 24 : 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, isIPad ? 20 : 14)
                        .background(
                            LinearGradient(
                                colors: [AppColor(hex: "DC3871"), AppColor(hex: "DC3871").opacity(0.75)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(isIPad ? 12 : 8)
                        .shadow(color: AppColor(hex: "DC3871").opacity(0.5), radius: 12, y: 6)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 32)
            }
        }
        .ignoresSafeArea()
    }
    
    func goNext() {
        if currentPage < imagePages.count - 1 {
            withAnimation {
                currentPage += 1
            }
        } else {
            // All images done, navigate to IAP
            navigateToIAP()
        }
    }
    
    func navigateToIAP() {
        // Mark onboarding as complete
        UserDefaults.standard.setValue("1", forKey: "AppOpenFirst")
        
        // Navigate to IAP screen
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            
            let iapView = MusicPlayerIAPView(isFromOnboarding: true)
            let hostingController = UIHostingController(rootView: iapView)
            hostingController.modalPresentationStyle = .fullScreen
            
            window.rootViewController = hostingController
            window.makeKeyAndVisible()
        }
    }
}

// MARK: - Color Helper
func AppColor(hex: String) -> SwiftUI.Color {
    let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
    var int: UInt64 = 0
    Scanner(string: hex).scanHexInt64(&int)
    let r = (int >> 16) & 0xFF
    let g = (int >> 8) & 0xFF
    let b = int & 0xFF
    return SwiftUI.Color(
        .sRGB,
        red: Double(r) / 255,
        green: Double(g) / 255,
        blue: Double(b) / 255
    )
}

// MARK: - Previews
#Preview("Wave Image") {
    ImageContentView()
        .preferredColorScheme(.dark)
}
