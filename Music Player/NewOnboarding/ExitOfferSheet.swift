//
//  ExitOfferSheet.swift
//  Music Player
//
//  Created on 28/10/25.
//

import SwiftUI
import StoreKit
import UIKit

struct ExitOfferSheet: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
    @ObservedObject var storeManager: StoreManager
    @State private var timeRemaining: Int = 600 // 10 minutes in seconds
    @State private var timer: Timer?
    @State private var sheetMaxHeight: CGFloat = 0
    
    var onGrabNow: () -> Void
    var onMaybeLater: () -> Void
    
    var isIPad: Bool {
        horizontalSizeClass == .regular && verticalSizeClass == .regular
    }
    
    // Get offer data from StoreKit 2 only (no API fallback)
    private var offerPercentage: String {
        storeManager.exitOfferDiscountText.replacingOccurrences(of: "%", with: "")
    }
    
    private var productTitle: String {
        storeManager.exitOfferPlanText
    }
    
    // Original price from StoreKit 2
    private var originalPrice: String {
        storeManager.exitOfferOriginalPrice
    }
    
    // Discounted price from StoreKit 2
    private var discountedPrice: String {
        storeManager.exitOfferPrice
    }
    
    // Check if we have valid data to display
    private var hasValidData: Bool {
        !discountedPrice.isEmpty && !originalPrice.isEmpty && !offerPercentage.isEmpty
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Semi-transparent background overlay
                SwiftUI.Color.black.opacity(0.65)
                    .ignoresSafeArea()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Dark grey background card, centered and non-scrollable
                    VStack(alignment: .center, spacing: 0) {
                        // LIMITED-TIME OFFER button - yellow background
                        Button(action: {}) {
                            Text("LIMITED-TIME OFFER")
                                .font(.system(size: isIPad ? 14 : 12, weight: .bold))
                                .foregroundColor(.black)
                                .frame(height: isIPad ? 36 : 32)
                                .padding(.horizontal, isIPad ? 26 : 22)
                                .background(SwiftUI.Color(hex: "F8BD40"))
                                .cornerRadius(isIPad ? 9 : 7)
                        }
                        .disabled(true)
                        .padding(.top, isIPad ? 18 : 14)
                        
                        // Title
                        Text("Best Deal Before You Go")
                            .font(.system(size: isIPad ? 30 : 26, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.top, isIPad ? 22 : 18)
                        
                        // Description
                        Text("Unlock premium sound, unlimited playback, and\nadvanced audio features — at a special price.")
                            .font(.system(size: isIPad ? 18 : 15, weight: .regular))
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, isIPad ? 34 : 26)
                            .padding(.top, isIPad ? 14 : 12)
                        
                        // Premium Offer Box - Yearly Premium title and prices in single HStack
                        if hasValidData {
                            VStack(alignment: .leading, spacing: isIPad ? 14 : 12) {
                                // Yearly Premium title and prices in single HStack
                                HStack(spacing: isIPad ? 12 : 8) {
                                    // Product title
                                    Text(productTitle.isEmpty ? "Yearly Premium" : productTitle)
                                        .font(.system(size: isIPad ? 21 : 18, weight: .regular))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    // Price section in one line (currency + amount)
                                    HStack(spacing: isIPad ? 10 : 8) {
                                        Text(originalPrice)
                                            .font(.system(size: isIPad ? 18 : 14, weight: .regular))
                                            .foregroundColor(.white.opacity(0.6))
                                            .strikethrough()
                                        
                                        Text(discountedPrice)
                                            .font(.system(size: isIPad ? 30 : 24, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .padding(.horizontal, isIPad ? 20 : 12)
                                .padding(.top, isIPad ? 18 : 16)
                                
                                // Renewal text - left aligned within the same box
                                Text("Renews at \(originalPrice)/year after 12 months")
                                    .font(.system(size: isIPad ? 16 : 14, weight: .regular))
                                    .foregroundColor(.white.opacity(0.7))
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, isIPad ? 20 : 12)
                                
                                // Divider line
                                Rectangle()
                                    .fill(SwiftUI.Color.white.opacity(0.2))
                                    .frame(height: 1)
                                    .padding(.horizontal, isIPad ? 20 : 12)
                                    .padding(.vertical, isIPad ? 12 : 10)
                                
                                // Feature list with checkmarks
                                VStack(alignment: .leading, spacing: isIPad ? 10 : 8) {
                                    FeatureRow(text: "One subscription", isIPad: isIPad)
                                    FeatureRow(text: "Cancel anytime", isIPad: isIPad)
                                    FeatureRow(text: "Auto-renewable", isIPad: isIPad)
                                }
                                .padding(.horizontal, isIPad ? 20 : 12)
                            }
                            .padding(.bottom, isIPad ? 18 : 14)
                            .background(SwiftUI.Color.black.opacity(0.5))
                            .cornerRadius(isIPad ? 16 : 12)
                            .padding(.horizontal, isIPad ? 26 : 12)
                            .padding(.top, isIPad ? 20 : 18)
                        }
                        
                        // Offer timer (inside the card, below price box)
                        HStack(spacing: isIPad ? 10 : 8) {
                            Image(systemName: "clock")
                                .font(.system(size: isIPad ? 16 : 14, weight: .medium))
                                .foregroundColor(.white)
                            
                            Text("Offer ends in \(formatTime(timeRemaining))")
                                .font(.system(size: isIPad ? 16 : 14, weight: .medium))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.horizontal, isIPad ? 22 : 18)
                        .padding(.top, isIPad ? 18 : 14)
                        .padding(.bottom, isIPad ? 12 : 8)
                        
                        // Unlock Premium Sound button - gradient pink
                        if hasValidData {
                            Button(action: {
                                onGrabNow()
                            }) {
                                Text("Unlock Premium Sound")
                                    .font(.system(size: isIPad ? 20 : 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: isIPad ? 56 : 50)
                                    .background(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                SwiftUI.Color(hex: "E4135C"),
                                                SwiftUI.Color(hex: "BB0041")
                                            ]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(isIPad ? 12 : 10)
                            }
                            .padding(.horizontal, isIPad ? 26 : 12)
                            .padding(.top, isIPad ? 22 : 18)
                        }
                        
                        // Continue with free version
                        Button(action: {
                            onMaybeLater()
                        }) {
                            Text("Continue with free version")
                                .font(.system(size: isIPad ? 16 : 14, weight: .regular))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .padding(.top, isIPad ? 14 : 12)
                        .padding(.bottom, isIPad ? 18 : 16)
                        
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .background(SwiftUI.Color(hex: "353535"))
                    .cornerRadius(isIPad ? 24 : 20)
                    .shadow(radius: 12)
                    .padding(.horizontal, isIPad ? 28 : 16)
                    .padding(.vertical, isIPad ? 24 : 18)

                    Spacer()
                }
                .padding(.horizontal, isIPad ? 24 : 8)
            }
        }
        .onAppear {
            startTimer()
            printDebugInfo()
            sheetMaxHeight = geometryHeightForLogging()
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    private func startTimer() {
        let timeLimit: TimeInterval = 600
        if let exitOfferStartTime = UserDefaults.standard.object(forKey: "ExitOfferStartTime") as? Date {
            let elapsed = Int(Date().timeIntervalSince(exitOfferStartTime))
            let remaining = max(0, Int(timeLimit) - elapsed)
            timeRemaining = remaining
            
            if remaining > 0 {
                timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                    if timeRemaining > 0 {
                        timeRemaining -= 1
                    } else {
                        stopTimer()
                        markExitOfferAsExpired()
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            } else {
                markExitOfferAsExpired()
                presentationMode.wrappedValue.dismiss()
            }
        } else {
            UserDefaults.standard.set(Date(), forKey: "ExitOfferStartTime")
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                if timeRemaining > 0 {
                    timeRemaining -= 1
                } else {
                    stopTimer()
                    markExitOfferAsExpired()
                    presentationMode.wrappedValue.dismiss()
                }
            }
        }
    }
    
    private func markExitOfferAsExpired() {
        UserDefaults.standard.set(true, forKey: "ExitOfferExpired")
        UserDefaults.standard.removeObject(forKey: "ExitOfferStartTime")
        print("🚫 Exit offer expired - will not show again")
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%d:%02d", minutes, secs)
    }
    
    private func printDebugInfo() {
        print("========== EXIT OFFER DEBUG INFO (STOREKIT 2) ==========")
        print("🎯 STOREKIT 2 OFFER DATA:")
        print("  - Exit Offer Price: \(storeManager.exitOfferPrice.isEmpty ? "LOADING..." : storeManager.exitOfferPrice)")
        print("  - Original Price: \(storeManager.exitOfferOriginalPrice.isEmpty ? "LOADING..." : storeManager.exitOfferOriginalPrice)")
        print("  - Discount Percentage: \(storeManager.exitOfferDiscountText.isEmpty ? "NONE" : storeManager.exitOfferDiscountText)")
        print("  - Plan Text: \(storeManager.exitOfferPlanText.isEmpty ? "NONE" : storeManager.exitOfferPlanText)")
        print("  - Offer Loaded: \(storeManager.isExitOfferProductLoaded)")
        
        print("\n📱 WHAT WILL BE DISPLAYED:")
        print("  - Product Title: \(productTitle.isEmpty ? "Special Offer" : productTitle)")
        print("  - Discount Percentage: \(offerPercentage)%")
        print("  - Original Price (strikethrough): \(originalPrice.isEmpty ? "EMPTY/LOADING" : originalPrice)")
        print("  - Discounted Price (shown): \(discountedPrice.isEmpty ? "EMPTY/LOADING" : discountedPrice)")
        print("  - Has Valid Data: \(hasValidData)")
        
        print("\n💡 HOW IT WORKS:")
        print("  - System checks for Intro, Win-Back, and Promo offers from App Store Connect")
        print("  - Automatically selects best offer based on user state")
        print("  - No separate exit offer product needed!")
        
        print("=======================================================\n")
    }
    
    private func geometryHeightForLogging() -> CGFloat {
        UIScreen.main.bounds.height * 0.75
    }
}

// Feature row with checkmark
struct FeatureRow: View {
    let text: String
    let isIPad: Bool
    
    var body: some View {
        HStack(spacing: isIPad ? 12 : 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: isIPad ? 18 : 16))
                .foregroundColor(SwiftUI.Color(hex: "F8BD40"))
            
            Text(text)
                .font(.system(size: isIPad ? 16 : 14, weight: .regular))
                .foregroundColor(.white)
        }
    }
}

// Extension for corner radius on specific corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

