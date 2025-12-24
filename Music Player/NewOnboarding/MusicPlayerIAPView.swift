//
//  MusicPlayerIAPView.swift
//  IAPScreens
//
//  Created by Marberx Technologies on 28/10/25.
//
import SwiftUI
import StoreKit

struct MusicPlayerIAPView: View {
    
    @State private var selectedPlan: PlanType = .yearly
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
    @ObservedObject private var storeManager = StoreManager.shared
    @State private var isLoading = false
    @State private var showCloseButton = false
    @State private var showExitOffer = false
    @State private var isExitOfferLoading = false
    
    var isFromOnboarding: Bool = false
    
    init(isFromOnboarding: Bool = false) {
        self.isFromOnboarding = isFromOnboarding
    }
    
    enum PlanType: Int {
        case monthly = 0
        case yearly = 1
        case lifetime = 2
    }
    
    var isIPad: Bool {
        horizontalSizeClass == .regular && verticalSizeClass == .regular
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                SwiftUI.Color.black.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Hero Image Section
                        ZStack(alignment: .bottom) {
                      
                            Image("MusicPlayer")
                                .resizable()
                                .scaledToFit()
                                .frame(width: geometry.size.width, height: isIPad ? 250 : 200)
                                .clipped()
                               
                            
                            // X Close Button - Show in both onboarding and home flows
                            if showCloseButton {
                                VStack {
                                    HStack {
                                        Button {
                                            // Check if exit offer should be shown
                                            if shouldShowExitOffer() {
                                                // Set start time when exit offer is first shown
                                                if UserDefaults.standard.object(forKey: "ExitOfferStartTime") == nil {
                                                    UserDefaults.standard.set(Date(), forKey: "ExitOfferStartTime")
                                                }
                                                showExitOffer = true
                                            } else {
                                                dismissAndRefresh()
                                            }
                                        } label: {
                                            Image(systemName: "xmark")
                                                .font(.system(size: isIPad ? 18 : 15, weight: .medium))
                                                .foregroundColor(.white.opacity(0.3))
                                                .frame(width: isIPad ? 36 : 28, height: isIPad ? 36 : 28)
                                                .background(SwiftUI.Color.black.opacity(0.3))
                                                .clipShape(Circle())
                                        }
                                        .padding(.top, isIPad ? 60 : 60)
                                        .padding(.leading, isIPad ? 30 : 20)
                                        
                                        Spacer()
                                    }
                                    Spacer()
                                }
                                .transition(.opacity)
                            }
                        }
                        .frame(width: geometry.size.width, height: isIPad ? 250 : 200)
                       
                        
                        // Further reduce spacing to bring the title closer to the image
                        VStack(spacing: isIPad ? 12 : 8) {
                     
                            // Premium Title
                            Text("Go Premium to Experience Music the Way You Love It")
                                .font(.system(size: isIPad ? min(geometry.size.width * 0.04, 36) : 20, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, isIPad ? 24 : 16)
                         
                            HStack {
                                Spacer()
                                LazyVGrid(
                                    columns: [
                                        GridItem(.flexible(), spacing: isIPad ? 20 : 10),
                                        GridItem(.flexible(), spacing: isIPad ? 20 : 10)
                                    ],
                                    alignment: .leading, spacing: isIPad ? 16 : 12
                                ) {
                                    PremiumFeatureRow(icon: "MusicFeature", iconColor: SwiftUI.Color(hex: "69D97D"), text: "Zero Ads Playback", isIPad: isIPad)
                                    PremiumFeatureRow(icon: "MusicFeature", iconColor: SwiftUI.Color(hex: "CA69D9"), text: "Advanced MP3 Cutter", isIPad: isIPad)
                                    PremiumFeatureRow(icon: "MusicFeature", iconColor: SwiftUI.Color(hex: "D9CF69"), text: "Richer, Clearer Sound", isIPad: isIPad)
                                    PremiumFeatureRow(icon: "MusicFeature", iconColor: SwiftUI.Color(hex: "D99469"), text: "Custom Themes", isIPad: isIPad)
                                    PremiumFeatureRow(icon: "MusicFeature", iconColor: SwiftUI.Color(hex: "D9696B"), text: "Unlimited Playlists", isIPad: isIPad)
                                    PremiumFeatureRow(icon: "MusicFeature", iconColor: SwiftUI.Color(hex: "69C4D9"), text: "Premium Wallpapers", isIPad: isIPad)
                                }
                                .frame(maxWidth: isIPad ? 600 : geometry.size.width - 32)
                               // Spacer()
                            }
                            .padding(.horizontal, isIPad ? 40 : 16)
                            .padding(.top, isIPad ? 24 : 10)
                            
                            // Choose a Plan Section
                            VStack(spacing: isIPad ? 25 : 18) {
                                Text("CHOOSE A PLAN")
                                    .font(.system(size: isIPad ? 18 : 14, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .tracking(2)
                                
                                VStack(spacing: isIPad ? 22 : 16) {
                                    // Yearly Plan
                                    DiagonalPlanCard(
                                        isSelected: selectedPlan == .yearly,
                                        title: "Yearly Plan",
                                        subtitle: storeManager.yearlySubtitle,
                                        price: storeManager.yearlyPrice,
                                        showBestValue: true,
                                        isIPad: isIPad,
                                        isLoading: storeManager.yearlyPrice.isEmpty
                                    ) {
                                        selectedPlan = .yearly
                                    }
                                    
                                    // Monthly Plan
                                    DiagonalPlanCard(
                                        isSelected: selectedPlan == .monthly,
                                        title: "Monthly Plan",
                                        subtitle: storeManager.monthlySubtitle,
                                        price: storeManager.monthlyPrice,
                                        showBestValue: false,
                                        isIPad: isIPad,
                                        isLoading: storeManager.monthlyPrice.isEmpty
                                    ) {
                                        selectedPlan = .monthly
                                    }
                                    
                                }
                                .padding(.horizontal, isIPad ? min(geometry.size.width * 0.15, 100) : 16)
                            }
                            .padding(.top, isIPad ? 24 : 10)
                            
                            // Auto renewal text
                            Text("Enjoy premium without worry - Cancel anytime")
                                .font(.system(size: isIPad ? 16 : 13, weight: .regular))
                                .foregroundColor(.white.opacity(0.7))
                                .padding(.top, isIPad ? 16 : 4)
                            
                            // Continue Button
                            Button {
                                handlePurchase()
                            } label: {
                                ZStack {
                                    SwiftUI.Color(hex: "C30447")
                                    
                                    if isLoading {
                                        ActivityIndicator(isAnimating: .constant(true), style: .large)
                                    } else {
                                        HStack(spacing: 8) {
                                            Text(selectedPlan == .monthly ? "START MY FREE TRIAL" : "CONTINUE")
                                                .font(.system(size: isIPad ? 22 : 18, weight: .bold))
                                                .foregroundColor(.white)
                                            
                                            Image(systemName: "arrow.right")
                                                .font(.system(size: isIPad ? 20 : 16, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: isIPad ? 64 : 54)
                                .cornerRadius(isIPad ? 12 : 10)
                            }
                            .disabled(isLoading)
                            .padding(.horizontal, isIPad ? min(geometry.size.width * 0.15, 100) : 28)
                            .padding(.top, isIPad ? 16 : 4)
                            
                            
                            Text("Renews automatically")
                                .font(.system(size: isIPad ? 16 : 13, weight: .regular))
                                .foregroundColor(.white.opacity(0.7))
                                .padding(.top, isIPad ? 16 : 0)
                            
                            // Footer Links
                            HStack(spacing: isIPad ? 15 : 10) {
                                Button("Terms of Use") {
                                    openURL(TermsURL)
                                }
                                Text("|").foregroundColor(.white.opacity(0.5))
                                Button("Restore") {
                                    restorePurchases()
                                }
                                Text("|").foregroundColor(.white.opacity(0.5))
                                Button("Privacy Policy") {
                                    openURL(PrivacyURL)
                                }
                            }
                            .font(.system(size: isIPad ? 16 : 13, weight: .regular))
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.top, isIPad ? 18 : 0)
                            .padding(.bottom, isIPad ? 60 : 20)
                        }
                    }
                }
                .ignoresSafeArea(edges: .top)
            }
            .overlay(
                // Exit Offer Sheet - using overlay for better presentation
                Group {
                    if showExitOffer {
                        ZStack {
                            ExitOfferSheet(
                                storeManager: storeManager,
                                onGrabNow: {
                                    handleExitOfferPurchase()
                                },
                                onMaybeLater: {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        showExitOffer = false
                                    }
                                    dismissAndRefresh()
                                }
                            )
                            .transition(.opacity)
                            .allowsHitTesting(!isExitOfferLoading)
                            
                            if isExitOfferLoading {
                                SwiftUI.Color.black.opacity(0.35)
                                    .ignoresSafeArea()
                                ActivityIndicator(isAnimating: .constant(true), style: .large)
                            }
                        }
                    }
                }
            )
        }
        .onAppear {
            UserDefaults.standard.setValue(true, forKey: "PremiumPayViewed")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showCloseButton = true
                }
            }
            
            // Only fetch products if not already loaded in splash screen
            // Check if prices are empty (not cached)
            if storeManager.yearlyPrice.isEmpty || storeManager.monthlyPrice.isEmpty {
                if NetworkManager.sharedInstance.isConnectedToInternet() {
                    if IS_SUBSCRIPTION_ENABLE == 1 {
                        print("📱 [IAP View] Prices not cached, fetching products...")
                        storeManager.fetchProducts()
                    }
                }
            } else {
                print("📱 [IAP View] Using cached prices from splash screen")
            }
            
            // Check if exit offer should be shown automatically (when entering from home within time limit)
            if !isFromOnboarding {
                // Show exit offer automatically if time is still valid
                // Start time will be set when exit offer is first shown
                checkAndShowExitOffer()
            }
        }
        .onChange(of: storeManager.isExitOfferProductLoaded) { isLoaded in
            // When exit offer product finishes loading, check if we should show it
            if !isFromOnboarding && isLoaded && !showExitOffer {
                checkAndShowExitOffer()
            }
        }
    }
    
    // MARK: - Exit Offer Logic
    
    private func checkAndShowExitOffer() {
        if shouldShowExitOfferAutomatically() {
            // Set start time when exit offer is first shown (if not already set)
            if UserDefaults.standard.object(forKey: "ExitOfferStartTime") == nil {
                UserDefaults.standard.set(Date(), forKey: "ExitOfferStartTime")
                print("⏰ [MusicPlayerIAPView] Exit offer start time set - timer begins")
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showExitOffer = true
                }
            }
        }
    }
    
    private func shouldShowExitOffer() -> Bool {
        // Check if exit offer has already expired (timer ran out)
        if UserDefaults.standard.bool(forKey: "ExitOfferExpired") {
            print("🚫 [MusicPlayerIAPView] Exit offer has expired - not showing again")
            return false
        }
        
        // Check if intro offer is available (loaded from StoreKit 2)
        if !storeManager.isExitOfferProductLoaded {
            print("🔒 [MusicPlayerIAPView] Intro offer not available, not showing exit offer")
            return false
        }
        
        // Show exit offer when user taps X button if:
        // 1. User is coming from onboarding (first install flow), OR
        // 2. It's first install (AppOpenFirst == "0"), OR
        // 3. User is inside app and time is still valid (or first time tapping X)
        
        let isFirstInstallFlow = isFromOnboarding || (UserDefaults.standard.string(forKey: "AppOpenFirst") ?? "0" == "0")
        
        if isFirstInstallFlow {
            // For onboarding/first install, always allow showing (time check happens in isExitOfferTimeValid)
            return true
        } else {
            // For inside app, show if no start time (first time) or time is still valid
            
            guard let exitOfferStartTime = UserDefaults.standard.object(forKey: "ExitOfferStartTime") as? Date else {
                // No start time set yet, so it's valid (first time showing via X button)
                return true
            }
            
            // Check if time is still valid
            return isExitOfferTimeValid()
        }
    }
    
    private func shouldShowExitOfferAutomatically() -> Bool {
        // Check if exit offer has already expired
        if UserDefaults.standard.bool(forKey: "ExitOfferExpired") {
            print("🚫 [MusicPlayerIAPView] Exit offer has expired - not showing automatically")
            return false
        }
        
        // Check if intro offer is available (loaded from StoreKit 2)
        if !storeManager.isExitOfferProductLoaded {
            print("🔒 [MusicPlayerIAPView] Intro offer not available, not showing exit offer automatically")
            return false
        }
        
        // Only show automatically if user has already seen it before (start time exists)
        // First time user must tap X button to see exit offer
        guard UserDefaults.standard.object(forKey: "ExitOfferStartTime") != nil else {
            print("🔒 [MusicPlayerIAPView] Exit offer not shown before, user must tap X first")
            return false
        }
        
        // Check if time is still valid (within 10 minutes from first view)
        return isExitOfferTimeValid()
    }
    
    private func isExitOfferTimeValid() -> Bool {
        guard let exitOfferStartTime = UserDefaults.standard.object(forKey: "ExitOfferStartTime") as? Date else {
            // No start time set yet, so it's not valid for automatic showing
            return false
        }
        
        let elapsed = Date().timeIntervalSince(exitOfferStartTime)
        let timeLimit: TimeInterval = 600 // 10 minutes in seconds
        
        if elapsed >= timeLimit {
            // Time limit expired, mark as expired and remove start time
            UserDefaults.standard.set(true, forKey: "ExitOfferExpired")
            UserDefaults.standard.removeObject(forKey: "ExitOfferStartTime")
            print("🚫 [MusicPlayerIAPView] Exit offer time expired - marked as expired")
            return false
        }
        
        return true
    }
    
    private func handleExitOfferPurchase() {
        guard !isExitOfferLoading else { return }
        isExitOfferLoading = true
        
        // Use special product ID to trigger StoreKit 2 offer purchase
        storeManager.purchase(productID: "EXIT_OFFER_SPECIAL") { success, error in
            if success {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showExitOffer = false
                }
                print("✅ Exit offer purchase successful")
                
                handleExitOfferSuccessFlow()
            } else {
                if let error = error {
                    if error == "Purchase cancelled" {
                        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let window = windowScene.windows.first,
                           let rootVC = window.rootViewController {
                            rootVC.view.makeToast(error, duration: 2.0, position: .bottom)
                        }
                        isExitOfferLoading = false
                    } else if error == "already_purchased" {
                        // Wait for Apple's native dialog to dismiss, then navigate
                        waitForAppleDialogDismissal(withTimeout: 5.0) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showExitOffer = false
                            }
                            isExitOfferLoading = false
                            if self.isFromOnboarding {
                                self.navigateToHome()
                            } else {
                                self.presentationMode.wrappedValue.dismiss()
                            }
                        }
                    } else {
                        print("❌ Exit offer purchase failed: \(error)")
                        isExitOfferLoading = false
                    }
                } else {
                    isExitOfferLoading = false
                }
            }
        }
    }
    
    private func handleExitOfferSuccessFlow() {
        // Mirror yearly/monthly success flow: wait for native dialog + backend, refresh, navigate
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                appDelegate.persistentContainer.viewContext.refreshAllObjects()
                try? appDelegate.persistentContainer.viewContext.save()
            }
            
            // Update app state
            App_Protocol.delegateHomeFuncs?.Verifypay()
            NotificationCenter.default.post(name: NSNotification.Name("UpdateAdVuImg"), object: nil)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                NotificationCenter.default.post(name: NSNotification.Name("UpdateAdVuImg"), object: nil)
            }
            
            // Prevent re-showing the exit offer
            UserDefaults.standard.set(true, forKey: "ExitOfferExpired")
            UserDefaults.standard.removeObject(forKey: "ExitOfferStartTime")
            
            // Navigate like the normal purchase flow
            if self.isFromOnboarding {
                self.navigateToHome()
            } else {
                self.presentationMode.wrappedValue.dismiss()
            }
        }
    }
    
    // Reset exit offer (for testing or if user purchases)
    private func resetExitOffer() {
        UserDefaults.standard.removeObject(forKey: "ExitOfferExpired")
        UserDefaults.standard.removeObject(forKey: "ExitOfferStartTime")
        print("🔄 [MusicPlayerIAPView] Exit offer reset")
    }
    
    // MARK: - Functions
    
    func handlePurchase() {
        guard !isLoading else { return }
        
        if !NetworkManager.sharedInstance.isConnectedToInternet() {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first,
               let rootVC = window.rootViewController {
                rootVC.view.makeToast("No internet connection", duration: 2.0, position: .bottom)
            }
            return
        }
        
        isLoading = true
        
        var productID = ""
        switch selectedPlan {
        case .monthly:
            productID = SUBSCRIPTIONID_One_month
        case .yearly:
            productID = SUBSCRIPTIONID_OneYear
        case .lifetime:
            productID = SUBSCRIPTIONID_LifeTime
        }
        
        storeManager.purchase(productID: productID) { success, message in
            isLoading = false
            
            if success {
                // ===== BUG 10 FIX (Part 1): Remove custom alert after purchase =====
                // OLD BUGGY CODE - Showed redundant custom alert:
                // if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                //    let window = windowScene.windows.first,
                //    let rootVC = window.rootViewController {
                //     let alert = UIAlertController(title: nil, message: "Purchase Successful!", preferredStyle: .alert)
                //     rootVC.present(alert, animated: true, completion: nil)
                //     
                //     DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                //         alert.dismiss(animated: true) {
                //             if self.isFromOnboarding {
                //                 self.navigateToHome()
                //             } else {
                //                 self.presentationMode.wrappedValue.dismiss()
                //             }
                //         }
                //     }
                // }
                //
                // NEW FIXED CODE - No custom alert, Apple's StoreKit shows native confirmation:
                // (Senior's UIKit code in PremiumPayViewController line 458 also doesn't show custom alert)
                
                // InsertSubscription_Recept (PaymentHistory line 179):
                // 1. Saves to CoreData synchronously (line 184-185)
                // 2. Makes ASYNC API call (line 196) - takes 2-3 seconds
                // 3. Shows toast "Paid successfully" when API completes (line 200)
                
                // IMPORTANT: Wait for Apple's native "You're all set" dialog to dismiss first
                // Apple shows confirmation for ~2 seconds, then we need time for API call
                // Total wait: 4 seconds to ensure smooth transition
                DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                    // Refresh CoreData context FIRST - critical!
                    if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                        appDelegate.persistentContainer.viewContext.refreshAllObjects()
                        try? appDelegate.persistentContainer.viewContext.save()
                    }
                    
                    App_Protocol.delegateHomeFuncs?.Verifypay()
                    NotificationCenter.default.post(name: NSNotification.Name("UpdateAdVuImg"), object: nil)
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        NotificationCenter.default.post(name: NSNotification.Name("UpdateAdVuImg"), object: nil)
                    }
                    
                    if self.isFromOnboarding {
                        self.navigateToHome()
                    } else {
                        self.presentationMode.wrappedValue.dismiss()
                    }
                    
                    self.isExitOfferLoading = false
                }
            } else {
             
                if let msg = message {
                    if msg == "Purchase cancelled" {
                        // User cancelled - show toast and stay on IAP screen
                        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let window = windowScene.windows.first,
                           let rootVC = window.rootViewController {
                            rootVC.view.makeToast(msg, duration: 2.0, position: .bottom)
                        }
                        // Stay on IAP screen (like PremiumPayViewController line 475-480)
                    } else if msg == "already_purchased" {
                        // Wait for Apple's native dialog to dismiss, then navigate
                        waitForAppleDialogDismissal(withTimeout: 5.0) {
                            if self.isFromOnboarding {
                                self.navigateToHome()
                            } else {
                                self.presentationMode.wrappedValue.dismiss()
                            }
                        }
                    }
                }
            }
        }
    }
    
    func restorePurchases() {
        guard !isLoading else { return }
        
        if !NetworkManager.sharedInstance.isConnectedToInternet() {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first,
               let rootVC = window.rootViewController {
                rootVC.view.makeToast("No internet connection", duration: 2.0, position: .bottom)
            }
            return
        }
        
        isLoading = true
        RestoreClass.shared.restoreData_Api()
        
        storeManager.restorePurchases { success, message in
            isLoading = false
            
    
            if success {
          
                DispatchQueue.main.asyncAfter(deadline: .now() + 4.5) {
                    // Refresh CoreData context to see latest changes
                    if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                        appDelegate.persistentContainer.viewContext.refreshAllObjects()
                        try? appDelegate.persistentContainer.viewContext.save()
                    }
                    
                    // GetSubscription_Recept already calls Verifypay() (line 151)
                    // But call it again to ensure UI updates
                    App_Protocol.delegateHomeFuncs?.Verifypay()
                    NotificationCenter.default.post(name: NSNotification.Name("UpdateAdVuImg"), object: nil)
                    
                    // Now navigate to Home AFTER subscription is updated
                    if self.isFromOnboarding {
                        self.navigateToHome()
                    } else {
                        self.presentationMode.wrappedValue.dismiss()
                    }
                }
          
            } else {
                // If restore failed, navigate to Home or dismiss
                DispatchQueue.main.async {
                    if self.isFromOnboarding {
                        self.navigateToHome()
                    } else {
                        self.presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    /// Polls for Apple's native alert dismissal (no custom alert). Runs completion after it's gone.
    private func waitForAppleDialogDismissal(retries: Int = 30, delay: TimeInterval = 0.2, withTimeout timeout: TimeInterval, onDismiss: @escaping () -> Void) {
        var remainingRetries = retries
        let deadline = Date().addingTimeInterval(timeout)
        
        func poll() {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                remainingRetries -= 1
                let timedOut = Date() > deadline || remainingRetries <= 0
                
                guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                      let window = windowScene.windows.first else {
                    onDismiss()
                    return
                }
                
                let hasPresented = window.rootViewController?.presentedViewController != nil
                if hasPresented && !timedOut {
                    poll()
                } else {
                    onDismiss()
                }
            }
        }
        
        poll()
    }
    
    func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
    
    private func dismissAndRefresh() {
        // Handle dismiss differently based on where IAP was shown from
        if isFromOnboarding {
            // From onboarding: Navigate to Home screen
            navigateToHome()
        } else {
            // From Home (tapping AdVuImg): Just dismiss
            presentationMode.wrappedValue.dismiss()
        }
    }
    
    private func navigateToHome() {
        // Navigate to home screen after IAP (from onboarding flow)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            
            // Load home from storyboard
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let homeVC = storyboard.instantiateViewController(withIdentifier: "PlayerMainViewController") as! PlayerMainViewController
            
            // Set as root with animation
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
                window.rootViewController = homeVC
            })
            window.makeKeyAndVisible()
        }
    }
}

// MARK: - Activity Indicator Wrapper
struct ActivityIndicator: UIViewRepresentable {
    @Binding var isAnimating: Bool
    let style: UIActivityIndicatorView.Style

    func makeUIView(context: UIViewRepresentableContext<ActivityIndicator>) -> UIActivityIndicatorView {
        let indicator = UIActivityIndicatorView(style: style)
        indicator.color = .white
        return indicator
    }

    func updateUIView(_ uiView: UIActivityIndicatorView, context: UIViewRepresentableContext<ActivityIndicator>) {
        isAnimating ? uiView.startAnimating() : uiView.stopAnimating()
    }
}

// MARK: - Plan Card
struct DiagonalPlanCard: View {
    let isSelected: Bool
    let title: String
    let subtitle: String
    let price: String
    let showBestValue: Bool
    let isIPad: Bool
    let isLoading: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button {
            onTap()
        } label: {
            ZStack(alignment: .topTrailing) {
                GeometryReader { cardGeometry in
                    ZStack {
                        RoundedRectangle(cornerRadius: isIPad ? 18 : 14)
                            .fill(SwiftUI.Color(hex: "D9D9D9").opacity(0.1))
                        
                        if isSelected {
                            DiagonalPinkShape(cardWidth: cardGeometry.size.width, isIPad: isIPad)
                                .fill(SwiftUI.Color(hex: "C30447"))
                        }
                        
                        HStack(spacing: 0) {
                            VStack(alignment: .leading, spacing: isIPad ? 8 : 5) {
                                Text(title)
                                    .font(.system(size: isIPad ? 20 : 16, weight: .semibold))
                                    .foregroundColor(.white)
                                
                                Text(subtitle)
                                    .font(.system(size: isIPad ? 13 : 10, weight: .medium))
                                    .foregroundColor(.white.opacity(0.88))
                                    .lineLimit(2)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            if isLoading {
                                ActivityIndicator(isAnimating: .constant(true), style: .medium)
                                    .padding(.leading, isIPad ? 20 : 16)
                            } else {
                                Text(price)
                                    .font(.system(size: isIPad ? 24 : 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.leading, isIPad ? 20 : 16)
                            }
                        }
                        .padding(.horizontal, isIPad ? 28 : 20)
                        .padding(.vertical, isIPad ? 28 : 20)
                    }
                    .frame(height: isIPad ? 100 : 80)
                    .clipShape(RoundedRectangle(cornerRadius: isIPad ? 18 : 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: isIPad ? 18 : 14)
                            .stroke(isSelected ? SwiftUI.Color(hex: "C30447") : SwiftUI.Color.white.opacity(0.2), lineWidth: isIPad ? 3.5 : 2.5)
                    )
                }
                .frame(height: isIPad ? 100 : 80)
                
                if showBestValue {
                    Text("BEST VALUE")
                        .font(.system(size: isIPad ? 13 : 10, weight: .bold))
                        .foregroundColor(SwiftUI.Color(hex: "C30447"))
                        .padding(.horizontal, isIPad ? 14 : 10)
                        .padding(.vertical, isIPad ? 7 : 5)
                        .background(.white)
                        .cornerRadius(isIPad ? 6 : 4)
                        .offset(x: isIPad ? -15 : -10, y: isIPad ? -15 : -10)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct DiagonalPinkShape: Shape {
    let cardWidth: CGFloat
    let isIPad: Bool
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        // Calculate price section width as a percentage of card width
        // This ensures it scales properly on all devices
        // Price section typically takes about 25-30% of the card width
        let priceSectionPercentage: CGFloat = isIPad ? 0.30 : 0.35
        let priceSectionWidth = rect.width * priceSectionPercentage
        
        // Diagonal offset - creates the diagonal effect
        // Larger offset on iPad for better visual effect
        let diagonalOffset: CGFloat = isIPad ? -50 : -40
        
        // Calculate the diagonal points
        let topX = rect.maxX - priceSectionWidth - diagonalOffset
        let bottomX = rect.maxX - priceSectionWidth
        
        // Ensure the diagonal doesn't go beyond the card bounds
        let clampedTopX = max(rect.minX, min(topX, rect.maxX))
        let clampedBottomX = max(rect.minX, min(bottomX, rect.maxX))
        
        path.move(to: CGPoint(x: clampedTopX, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: clampedBottomX, y: rect.maxY))
        path.closeSubpath()
        
        return path
    }
}

struct PremiumFeatureRow: View {
    let icon: String
    let iconColor: SwiftUI.Color
    let text: String
    let isIPad: Bool
    
    var body: some View {
        HStack(spacing: isIPad ? 10 : 5) {
            Image(icon)
                .resizable()
                .frame(width: isIPad ? 22 : 18, height: isIPad ? 22 : 18)
                .colorMultiply(iconColor)
            
            Text(text)
                .font(.system(size: isIPad ? 16 : 12, weight: .regular))
                .foregroundColor(.white)
                .lineLimit(1)
                .multilineTextAlignment(.leading)
            
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
    }
}

extension SwiftUI.Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    MusicPlayerIAPView()
}
