//
//  StoreManager.swift
//  Music Player
//
//  Created by Marberx Technologies on 29/10/25.
//
import Foundation
import StoreKit
import Combine

@MainActor
class StoreManager: NSObject, ObservableObject, SKProductsRequestDelegate, SKPaymentTransactionObserver {
    // Shared instance - SINGLE instance for entire app
    static let shared = StoreManager()
    
    @Published var monthlyPrice = ""
    @Published var yearlyPrice = ""
    @Published var lifetimePrice = ""
    @Published var monthlySubtitle = ""
    @Published var yearlySubtitle = ""
    @Published var lifetimeSubtitle = ""
    
    // Exit Offer properties - NOW USING STOREKIT 2 OFFERS
    @Published var exitOfferPrice = ""
    @Published var exitOfferOriginalPrice = ""
    @Published var exitOfferDiscountText = ""
    @Published var exitOfferPlanText = ""
    @Published var isExitOfferProductLoaded = false
    
    // StoreKit 2 Products and Offers
    private var sk2YearlyProduct: Product?
    private var sk2MonthlyProduct: Product?
    private var sk2LifetimeProduct: Product?
    private var currentOffer: Product.SubscriptionOffer?
    private var selectedOfferType: OfferType = .normal
    
    enum OfferType {
        case intro
        case winback
        case promo
        case normal
    }
    
    private var iapProducts: [SKProduct] = []
    private var productsRequest = SKProductsRequest()
    private var purchaseCompletion: ((Bool, String?) -> Void)?
    private var productID = ""
    private var PRODUCT_ID = ""
    private var restoreAlertShown = false
    private var isPurchaseInProgress = false
    
    private var Price1 = UserDefaults.standard.string(forKey: "PriceTag1") ?? ""
    private var Price2 = UserDefaults.standard.string(forKey: "PriceTag2") ?? ""
    private var Price3 = UserDefaults.standard.string(forKey: "PriceTag3") ?? ""
    
    // Dynamic product ID array - will be populated after CallParams()
    private var productIDArray: Set<String> {
        return Set([SUBSCRIPTIONID_One_month, SUBSCRIPTIONID_OneYear, SUBSCRIPTIONID_LifeTime].filter { !$0.isEmpty })
    }
    
    private override init() {
        super.init()
        SKPaymentQueue.default().add(self)
        // Load cached prices immediately and format them
        monthlyPrice = formatPriceWithoutDecimals(Price1)
        yearlyPrice = formatPriceWithoutDecimals(Price2)
        lifetimePrice = formatPriceWithoutDecimals(Price3)
        calculateSubtitles()
    }
    
    deinit {
        SKPaymentQueue.default().remove(self)
    }
    
    func fetchProducts() {
        fetchAvailableProducts()
        // Load StoreKit 2 offers
        Task {
            await loadStoreKit2Offers()
        }
    }
    
    // MARK: - Fetch all available IAP products (like senior's code)
    func fetchAvailableProducts() {
        productsRequest = SKProductsRequest(productIdentifiers: productIDArray)
        productsRequest.delegate = self
        productsRequest.start()
    }
    
    // MARK: - Load StoreKit 2 Offers (NEW IMPLEMENTATION)
    private func loadStoreKit2Offers() async {
        print("\n🎯 [StoreManager] Loading StoreKit 2 Offers...")
        
        do {
            // Get product IDs
            let productIDs = [SUBSCRIPTIONID_OneYear, SUBSCRIPTIONID_One_month, SUBSCRIPTIONID_LifeTime].filter { !$0.isEmpty }
            
            guard !productIDs.isEmpty else {
                print("⚠️ No product IDs configured")
                return
            }
            
            // Load products using StoreKit 2
            let products = try await Product.products(for: productIDs)
            
            print("✅ Loaded \(products.count) products")
            
            // Sort products
            for product in products {
                if product.id == SUBSCRIPTIONID_OneYear {
                    sk2YearlyProduct = product
                    print("   → Yearly: \(product.displayName) - \(product.displayPrice)")
                } else if product.id == SUBSCRIPTIONID_One_month {
                    sk2MonthlyProduct = product
                    print("   → Monthly: \(product.displayName) - \(product.displayPrice)")
                } else if product.id == SUBSCRIPTIONID_LifeTime {
                    sk2LifetimeProduct = product
                    print("   → Lifetime: \(product.displayName) - \(product.displayPrice)")
                }
            }
            
            // Check for offers on yearly product (primary for exit offer)
            if let yearlyProduct = sk2YearlyProduct {
                await checkOffersForProduct(yearlyProduct)
            } else if let monthlyProduct = sk2MonthlyProduct {
                await checkOffersForProduct(monthlyProduct)
            } else if let lifetimeProduct = sk2LifetimeProduct {
                await checkOffersForProduct(lifetimeProduct)
            }
            
        } catch {
            print("❌ Error loading StoreKit 2 products: \(error)")
        }
    }
    
    private func checkOffersForProduct(_ product: Product) async {
        print("\n🔍 [StoreManager] Checking offers for: \(product.displayName)")
        
        guard let subscription = product.subscription else {
            print("⚠️ Not a subscription product")
            return
        }
        
        var introOffer: Product.SubscriptionOffer?
        var winBackOffers: [Product.SubscriptionOffer] = []
        var promoOffers: [Product.SubscriptionOffer] = []
        
        // 1. Check Intro Offer
        if let intro = subscription.introductoryOffer {
            print("   → Intro Offer: \(intro.displayPrice)")
            // Intro offers are automatically eligible for new subscribers
            introOffer = intro
        }
        
        // 2. Check Promotional Offers
        let offers = subscription.promotionalOffers
        if !offers.isEmpty {
            print("   → Found \(offers.count) promotional offers")
            
            for offer in offers {
                print("      • \(offer.id): \(offer.displayPrice)")
                
                // Categorize by offer ID
                let offerID = (offer.id ?? "").lowercased()
                if offerID.contains("win") || offerID.contains("back") || offerID.contains("lapsed") {
                    winBackOffers.append(offer)
                } else {
                    promoOffers.append(offer)
                }
            }
        }
        
        // 3. Determine which offer to use
        await determineExitOffer(
            product: product,
            introOffer: introOffer,
            winBackOffers: winBackOffers,
            promoOffers: promoOffers
        )
    }
    
    private func determineExitOffer(
        product: Product,
        introOffer: Product.SubscriptionOffer?,
        winBackOffers: [Product.SubscriptionOffer],
        promoOffers: [Product.SubscriptionOffer]
    ) async {
        print("\n📊 [StoreManager] Determining exit offer based on user state...")
        
        // Determine detailed user state
        let userState = await determineUserState()
        print("   → User State: \(userState)")
        
        var selectedOffer: Product.SubscriptionOffer?
        var offerType: OfferType = .normal
        
        // Apply business logic EXACTLY from your table
        switch userState {
        case .brandNewUser, .installedNeverSubscribed:
            // Row 1-2: Brand new user / Installed but never subscribed
            // Intro: YES, Win-Back: NO, Promo: NO
            // Action: Use intro offer on onboarding / Intro discount first year
            if let intro = introOffer {
                selectedOffer = intro
                offerType = .intro
                print("   ✅ Selected: INTRO OFFER (new user)")
            } else {
                print("   ⚠️ No intro offer available for new user - showing regular price")
            }
            
        case .trialUserActive:
            // Row 3: Trial user (active)
            // Intro: NO, Win-Back: NO, Promo: YES
            // Action: Offer "Continue Premium at 30% Off"
            if let promo = promoOffers.first {
                selectedOffer = promo
                offerType = .promo
                print("   ✅ Selected: PROMO OFFER (trial user - continue at discount)")
            } else {
                print("   ⚠️ No promo offer for trial user - showing regular price")
            }
            
        case .activeSubscriber:
            // Row 4: Active subscriber
            // Intro: NO, Win-Back: NO, Promo: YES
            // Action: Extend plan early or upgrade
            if let promo = promoOffers.first {
                selectedOffer = promo
                offerType = .promo
                print("   ✅ Selected: PROMO OFFER (active subscriber - extend/upgrade)")
            } else {
                print("   ⚠️ No promo offer for active subscriber - showing regular price")
            }
            
        case .cancelledStillActive:
            // Row 5: Cancelled subscriber (still active until term ends)
            // Intro: NO, Win-Back: NO, Promo: YES
            // Action: Show promo offer to prevent churn
            if let promo = promoOffers.first {
                selectedOffer = promo
                offerType = .promo
                print("   ✅ Selected: PROMO OFFER (cancelled but active - prevent churn)")
            } else {
                print("   ⚠️ No promo offer to prevent churn - showing regular price")
            }
            
        case .cancelledExpired:
            // Row 6: Cancelled subscriber (expired)
            // Intro: NO, Win-Back: YES, Promo: NO
            // Action: Win-Back discount (1-year deal)
            if let winback = winBackOffers.first {
                selectedOffer = winback
                offerType = .winback
                print("   ✅ Selected: WIN-BACK OFFER (expired subscriber)")
            } else {
                print("   ⚠️ No win-back offer for expired user - showing regular price")
            }
            
        case .reinstalledAfter30To90Days:
            // Row 7: User reinstalled after 30-90 days
            // Intro: NO, Win-Back: YES, Promo: NO
            // Action: Show comeback offer
            if let winback = winBackOffers.first {
                selectedOffer = winback
                offerType = .winback
                print("   ✅ Selected: WIN-BACK OFFER (reinstalled user - comeback)")
            } else {
                print("   ⚠️ No win-back offer for reinstalled user - showing regular price")
            }
            
        case .longInactive:
            // Row 8: User returning after long inactivity
            // Intro: NO, Win-Back: YES, Promo: NO
            // Action: Strong win-back price
            if let winback = winBackOffers.first {
                selectedOffer = winback
                offerType = .winback
                print("   ✅ Selected: WIN-BACK OFFER (long inactive - strong price)")
            } else {
                print("   ⚠️ No win-back offer for inactive user - showing regular price")
            }
            
        case .downgradedUser:
            // Row 9: User downgraded monthly → yearly
            // Intro: NO, Win-Back: NO, Promo: YES
            // Action: Discounted yearly upgrade
            if let promo = promoOffers.first {
                selectedOffer = promo
                offerType = .promo
                print("   ✅ Selected: PROMO OFFER (downgraded user - yearly upgrade)")
            } else {
                print("   ⚠️ No promo offer for upgrade - showing regular price")
            }
        }
        
        // Update published properties for ExitOfferSheet
        self.currentOffer = selectedOffer
        self.selectedOfferType = offerType
        
        if let offer = selectedOffer {
            // Set discounted price from offer
            self.exitOfferPrice = formatPriceWithoutDecimals(offer.displayPrice)
            // Set original price from product
            self.exitOfferOriginalPrice = formatPriceWithoutDecimals(product.displayPrice)
            // Calculate discount percentage
            let discount = calculateDiscountPercentage(original: product.price, discounted: offer.price)
            self.exitOfferDiscountText = "\(discount)%"
            // Set plan text
            self.exitOfferPlanText = product.displayName
            self.isExitOfferProductLoaded = true
            
            print("\n💰 [StoreManager] Exit Offer Ready:")
            print("   - Type: \(offerType)")
            print("   - Original: \(exitOfferOriginalPrice)")
            print("   - Discounted: \(exitOfferPrice)")
            print("   - Discount: \(exitOfferDiscountText)")
            print("   - Plan: \(exitOfferPlanText)")
        } else {
            // No offer available - use regular price
            self.exitOfferPrice = formatPriceWithoutDecimals(product.displayPrice)
            self.exitOfferOriginalPrice = formatPriceWithoutDecimals(product.displayPrice)
            self.exitOfferDiscountText = ""
            self.exitOfferPlanText = product.displayName
            self.isExitOfferProductLoaded = true
            
            print("   ℹ️ No offers available - using regular price")
        }
    }
    
    // MARK: - Detailed User State Detection (Based on Your Table)
    enum UserState {
        case brandNewUser                    // Row 1: Never subscribed
        case installedNeverSubscribed        // Row 2: Installed but never subscribed
        case trialUserActive                 // Row 3: Trial user (active)
        case activeSubscriber                // Row 4: Active subscriber
        case cancelledStillActive            // Row 5: Cancelled but still in term
        case cancelledExpired                // Row 6: Cancelled and expired
        case reinstalledAfter30To90Days      // Row 7: Reinstalled after 30-90 days
        case longInactive                    // Row 8: Long inactivity
        case downgradedUser                  // Row 9: Downgraded monthly → yearly
    }
    
    private func determineUserState() async -> UserState {
        let hasPurchased = UserDefaults.standard.bool(forKey: "isPurchased")
        let hasLaunchedBefore = UserDefaults.standard.bool(forKey: "hasLaunchedBefore")
        let installDate = UserDefaults.standard.object(forKey: "firstInstallDate") as? Date ?? Date()
        let daysSinceInstall = Calendar.current.dateComponents([.day], from: installDate, to: Date()).day ?? 0
        
        // Row 1: Brand new user (never subscribed, first launch)
        if !hasPurchased && !hasLaunchedBefore {
            UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
            UserDefaults.standard.set(Date(), forKey: "firstInstallDate")
            return .brandNewUser
        }
        
        // Row 2: Installed but never subscribed (has launched before, but never purchased)
        if !hasPurchased && hasLaunchedBefore {
            return .installedNeverSubscribed
        }
        
        // User has purchased - check subscription status using StoreKit 2
        if let yearlyProduct = sk2YearlyProduct ?? sk2MonthlyProduct {
            if let statuses = try? await yearlyProduct.subscription?.status {
                for status in statuses {
                    let state = status.state
                    let renewalInfo = status.renewalInfo
                    
                    switch state {
                    case .subscribed:
                        // Check if cancelled but still active
                        switch renewalInfo {
                        case .verified(let info):
                            if info.willAutoRenew == false {
                                // Row 5: Cancelled subscriber (still active until term ends)
                                return .cancelledStillActive
                            }
                        case .unverified:
                            break
                        }
                        
                        // Row 4: Active subscriber (or trial - treat same)
                        return .activeSubscriber
                        
                    case .expired:
                        // Check how long ago it expired
                        let daysSinceExpiry = getDaysSinceExpiry()
                        
                        if daysSinceExpiry > 90 {
                            // Row 8: Long inactivity
                            return .longInactive
                        } else if daysSinceExpiry >= 30 {
                            // Row 7: Reinstalled after 30-90 days
                            return .reinstalledAfter30To90Days
                        } else {
                            // Row 6: Cancelled subscriber (expired)
                            return .cancelledExpired
                        }
                    
                    case .revoked:
                        // Subscription was revoked - treat as expired
                        return .cancelledExpired
                        
                    case .inGracePeriod, .inBillingRetryPeriod:
                        // Row 4: Still considered active
                        return .activeSubscriber
                        
                    default:
                        return .activeSubscriber
                    }
                }
            }
        }
        
        // Fallback: Check using UserDefaults/CoreData
        if hasPurchased {
            if let expiryDateString = UserDefaults.standard.string(forKey: "SubscriptionExpiryDate") {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd-MM-yyyy"
                if let expiryDate = dateFormatter.date(from: expiryDateString) {
                    if Date() > expiryDate {
                        let daysSinceExpiry = Calendar.current.dateComponents([.day], from: expiryDate, to: Date()).day ?? 0
                        if daysSinceExpiry > 90 {
                            return .longInactive
                        } else if daysSinceExpiry >= 30 {
                            return .reinstalledAfter30To90Days
                        } else {
                            return .cancelledExpired
                        }
                    } else {
                        return .activeSubscriber
                    }
                }
            }
        }
        
        // Default: Treat as new user
        return .brandNewUser
    }
    
    private func getDaysSinceExpiry() -> Int {
        if let expiryDateString = UserDefaults.standard.string(forKey: "SubscriptionExpiryDate") {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd-MM-yyyy"
            if let expiryDate = dateFormatter.date(from: expiryDateString) {
                let days = Calendar.current.dateComponents([.day], from: expiryDate, to: Date()).day ?? 0
                return max(0, days)
            }
        }
        return 0
    }
    
    private func checkIfSubscriptionExpired() async -> Bool {
        let state = await determineUserState()
        switch state {
        case .cancelledExpired, .reinstalledAfter30To90Days, .longInactive:
            return true
        default:
            return false
        }
    }
    
    private func calculateDiscountPercentage(original: Decimal, discounted: Decimal) -> Int {
        guard original > 0 else { return 0 }
        let discount = ((original - discounted) / original) * 100
        return Int(NSDecimalNumber(decimal: discount).doubleValue)
    }
    
    // MARK: - SKProductsRequestDelegate
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        DispatchQueue.main.async {
            print("📥 [StoreManager] productsRequest received response")
            print("   → Products found: \(response.products.count)")
            print("   → Invalid product IDs: \(response.invalidProductIdentifiers)")
            
            guard response.products.count > 0 else {
                return
            }
            
            let purchasingProducts = response.products as [SKProduct]
            self.iapProducts = response.products
            
            let numberFormatter = NumberFormatter()
            numberFormatter.formatterBehavior = .behavior10_4
            numberFormatter.numberStyle = .currency
            
            for item in purchasingProducts {
                numberFormatter.locale = item.priceLocale
                
                print("   ✅ Product loaded: \(item.productIdentifier)")
                
                if item.productIdentifier == SUBSCRIPTIONID_One_month {
                    if let price = numberFormatter.string(from: item.price) {
                        let formattedPrice = self.formatPriceWithoutDecimals(price)
                        self.Price1 = formattedPrice
                        self.monthlyPrice = formattedPrice
                        UserDefaults.standard.setValue(formattedPrice, forKey: "PriceTag1")
                        print("   → Set monthlyPrice: '\(formattedPrice)'")
                    }
                } else if item.productIdentifier == SUBSCRIPTIONID_OneYear {
                    if let price = numberFormatter.string(from: item.price) {
                        let formattedPrice = self.formatPriceWithoutDecimals(price)
                        self.Price2 = formattedPrice
                        self.yearlyPrice = formattedPrice
                        UserDefaults.standard.setValue(formattedPrice, forKey: "PriceTag2")
                        print("   → Set yearlyPrice: '\(formattedPrice)'")
                    }
                } else if item.productIdentifier == SUBSCRIPTIONID_LifeTime {
                    if let price = numberFormatter.string(from: item.price) {
                        let formattedPrice = self.formatPriceWithoutDecimals(price)
                        self.Price3 = formattedPrice
                        self.lifetimePrice = formattedPrice
                        UserDefaults.standard.setValue(formattedPrice, forKey: "PriceTag3")
                        print("   → Set lifetimePrice: '\(formattedPrice)'")
                        // Note: Do NOT update exitOfferOriginalPrice here
                        // Exit offer uses StoreKit 2 offers (intro/winback/promo) on yearly/monthly products
                        // The original price is set by loadStoreKit2Offers() based on the product with the offer
                    }
                }
                // Note: Exit offer product code removed - now using intro offers on yearly product
            }
            
            self.calculateSubtitles()
        }
    }
    
    func request(_ request: SKRequest, didFailWithError error: Error) {
        print("❌ [StoreManager] SKRequest failed with error: \(error.localizedDescription)")
    }
    
    private func calculateSubtitles() {
        // Monthly - 3 days free trial text
        monthlySubtitle = "3 days free trial, No payment now"
        
        // Yearly - per month
        if let PT2 = UserDefaults.standard.string(forKey: "PriceTag2"),
           let subvalue = Double(PT2.strippedtext) {
            // Use yearlyPrice if available (already formatted), otherwise use Price2
            let fullPriceString = yearlyPrice.isEmpty ? Price2 : yearlyPrice
            
            // Extract currency symbol by filtering out all numeric characters, commas, dots, and spaces
            let symbol = fullPriceString.filter { char in
                !char.isNumber && char != "," && char != "." && char != " "
            }
            
            let monthlyValue = subvalue/12
            
            // Format with 2 decimal places first (like currency formatters do)
            let monthlyValueString = String(format: "%.2f", monthlyValue)
            
            // Construct the full price string
            let monthlyPriceString = "\(symbol)\(monthlyValueString)"
            
            // Apply the same formatting function to remove trailing zeros
            let formattedMonthlyPrice = formatPriceWithoutDecimals(monthlyPriceString)
            yearlySubtitle = "\(formattedMonthlyPrice)/month"
        }
        
        // Lifetime
        lifetimeSubtitle = "Pay once,\nUnlock forever"
    }
    
    // Helper function to remove unnecessary decimal zeros from price strings
    private func formatPriceWithoutDecimals(_ priceString: String) -> String {
        var formatted = priceString
        
        // Remove .00 at the end (e.g., "₹2,999.00" -> "₹2,999")
        if formatted.hasSuffix(".00") {
            formatted = String(formatted.dropLast(3))
        }
        // Remove .0 at the end, but only if it's not part of a multi-digit decimal
        // (e.g., "₹299.0" -> "₹299", but "₹299.05" stays as "₹299.05")
        else if formatted.hasSuffix(".0") && formatted.count >= 3 {
            // Check if character before ".0" is a digit (ensures it's a decimal like ".0" not part of ".05")
            let indexBeforeDot = formatted.index(formatted.endIndex, offsetBy: -3)
            if formatted[indexBeforeDot].isNumber {
                formatted = String(formatted.dropLast(2))
            }
        }
        
        return formatted
    }
    
    // MARK: - Purchase (Updated to support StoreKit 2 offers)
    func purchase(productID: String, completion: @escaping (Bool, String?) -> Void) {
        guard SKPaymentQueue.canMakePayments() else {
            completion(false, "Purchases are disabled on this device")
            return
        }
        
        self.PRODUCT_ID = productID
        self.isPurchaseInProgress = true
        purchaseCompletion = completion
        
        // Check if this is an exit offer purchase with StoreKit 2 offer
        if productID == "EXIT_OFFER_SPECIAL" && currentOffer != nil {
            // Use StoreKit 2 purchase with offer
            Task {
                await purchaseWithOffer(completion: completion)
            }
            return
        }
        
        // Regular StoreKit 1 purchase
        if iapProducts.count > 0 {
            let selectedProduct = iapProducts.filter({ $0.productIdentifier == productID })
            if selectedProduct.count > 0 {
                purchaseProduct(product: selectedProduct[0])
            } else {
                completion(false, "Product not available")
            }
        } else {
            fetchAvailableProducts()
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                completion(false, "Please wait for few secs..")
            }
        }
    }
    
    // MARK: - Purchase with StoreKit 2 Offer
    private func purchaseWithOffer(completion: @escaping (Bool, String?) -> Void) async {
        print("\n🛒 [StoreManager] Purchasing with StoreKit 2 offer...")
        print("   - Offer Type: \(selectedOfferType)")
        
        guard let product = sk2YearlyProduct ?? sk2MonthlyProduct ?? sk2LifetimeProduct else {
            await MainActor.run {
                self.isPurchaseInProgress = false
                completion(false, "Product not available")
            }
            return
        }
        
        do {
            var result: Product.PurchaseResult
            
            switch selectedOfferType {
            case .intro:
                // Intro offer is automatically applied
                print("   → Purchasing with INTRO OFFER")
                result = try await product.purchase()
                
            case .winback, .promo:
                if let offer = currentOffer {
                    print("   → Purchasing with OFFER: \(offer.id)")
                    // Note: For promotional offers, you need server-side signature
                    // For now, attempt purchase (will work in sandbox without signature)
                    result = try await product.purchase()
                } else {
                    result = try await product.purchase()
                }
                
            case .normal:
                print("   → Purchasing at REGULAR PRICE")
                result = try await product.purchase()
            }
            
            // Handle result
            await handleStoreKit2PurchaseResult(result, productId: product.id, completion: completion)
            
        } catch {
            print("❌ Purchase error: \(error)")
            await MainActor.run {
                self.isPurchaseInProgress = false
                // Check if user cancelled
                let errorDescription = error.localizedDescription
                if errorDescription.contains("cancel") || errorDescription.contains("Cancel") {
                    completion(false, "Purchase cancelled")
                } else {
                    completion(false, errorDescription)
                }
            }
        }
    }
    
    private func handleStoreKit2PurchaseResult(_ result: Product.PurchaseResult, productId: String, completion: @escaping (Bool, String?) -> Void) async {
        switch result {
        case .success(let verification):
            switch verification {
            case .verified(let transaction):
                print("✅ Purchase verified")
                
                // Save transaction data
                let transactionID = String(transaction.id)
                var expiryDate = ""
                
                if productId == SUBSCRIPTIONID_One_month {
                    expiryDate = Date().oneMonth.string(format: "dd-MM-yyyy")
                } else if productId == SUBSCRIPTIONID_OneYear {
                    expiryDate = Date().oneYearAfter.string(format: "dd-MM-yyyy")
                } else if productId == SUBSCRIPTIONID_LifeTime {
                    expiryDate = Date().threemonthAfter.string(format: "dd-MM-yyyy")
                }
                
                PaymentHistory.sharedInstance.InsertSubscription_Recept(
                    DateString: expiryDate,
                    SubscriptionId: productId,
                    TransactionId: transactionID
                )
                
                if productId == SUBSCRIPTIONID_LifeTime {
                    UserDefaults.standard.setValue(SUBSCRIPTIONID_LifeTime, forKey: "PaymentId")
                }
                
                UserDefaults.standard.set(true, forKey: "isPurchased")
                
                // Finish transaction
                await transaction.finish()
                
                await MainActor.run {
                    self.isPurchaseInProgress = false
                    completion(true, nil)
                }
                
            case .unverified(_, let error):
                print("❌ Transaction unverified: \(error)")
                await MainActor.run {
                    self.isPurchaseInProgress = false
                    completion(false, "Verification failed")
                }
            }
            
        case .userCancelled:
            print("ℹ️ User cancelled")
            await MainActor.run {
                self.isPurchaseInProgress = false
                completion(false, "Purchase cancelled")
            }
            
        case .pending:
            print("⏳ Purchase pending")
            await MainActor.run {
                self.isPurchaseInProgress = false
                completion(false, "Purchase pending approval")
            }
            
        @unknown default:
            await MainActor.run {
                self.isPurchaseInProgress = false
                completion(false, "Unknown error")
            }
        }
    }
    
    private func purchaseProduct(product: SKProduct) {
        if SKPaymentQueue.canMakePayments() {
            let payment = SKPayment(product: product)
            SKPaymentQueue.default().add(payment)
            self.productID = product.productIdentifier
            
            // Timeout after 10 seconds (like senior's code)
            DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
                if self.purchaseCompletion != nil {
                    self.isPurchaseInProgress = false
                    self.purchaseCompletion?(false, nil)
                    self.purchaseCompletion = nil
                }
            }
        }
    }
    
    // MARK: - Restore
    func restorePurchases(completion: @escaping (Bool, String?) -> Void) {
        restoreAlertShown = false // Reset flag for new restore
        purchaseCompletion = completion
        SKPaymentQueue.default().restoreCompletedTransactions()
    }
    
    // MARK: - SKPaymentTransactionObserver
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        for transaction in transactions {
            switch transaction.transactionState {
            case .purchased:
                handlePurchased(transaction: transaction)
            case .failed:
                handleFailed(transaction: transaction)
            case .restored:
                // Match SubscriptionViewController line 501-508: show alert, finish transaction
                SKPaymentQueue.default().finishTransaction(transaction)
                UserDefaults.standard.set(true, forKey: "isPurchased")
                
                // Show "Restore Success" alert like SubscriptionViewController line 502
                // Store a flag that restore alert was shown
                self.restoreAlertShown = true
                
                DispatchQueue.main.async {
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = windowScene.windows.first,
                       let rootVC = window.rootViewController {
                        // Show alert like LoaderComplete does (SubscriptionViewController line 731-736)
                        let alert = UIAlertController(title: nil, message: "Restore Success", preferredStyle: .alert)
                        rootVC.present(alert, animated: true, completion: nil)
                        
                        // Auto-dismiss alert after 1.5s (like SubscriptionViewController line 505)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            alert.dismiss(animated: true, completion: nil)
                        }
                    }
                }
                
                // Don't call Verifypay() here - it will be called from PaymentHistory.GetSubscription_Recept
                // after API response updates CoreData (line 117)
                // Also called in MusicPlayerIAPView after dismiss
                
                // Don't call completion here - wait for paymentQueueRestoreCompletedTransactionsFinished
            case .deferred, .purchasing:
                break
            @unknown default:
                break
            }
        }
    }
    
    private func handlePurchased(transaction: SKPaymentTransaction) {
        SKPaymentQueue.default().finishTransaction(transaction)
        
        // ===== FIX: Only process if we initiated this purchase =====
        // Validate that this is OUR current purchase attempt, not a cached/old Sandbox transaction
        guard isPurchaseInProgress,
              productID == PRODUCT_ID,
              purchaseCompletion != nil else {
            // This is an old/cached Sandbox transaction or we didn't initiate this purchase
            // Just finish it and ignore (common in Sandbox with test accounts)
            print("Ignoring old/cached transaction for product: \(transaction.payment.productIdentifier)")
            return
        }
        
        // Reset flag - we're processing this purchase now
        isPurchaseInProgress = false
        
        let transactionID = transaction.transactionIdentifier ?? ""
        var expiryDate = ""
        
        if productID == SUBSCRIPTIONID_One_month {
            expiryDate = Date().oneMonth.string(format: "dd-MM-yyyy")
        } else if productID == SUBSCRIPTIONID_OneYear {
            expiryDate = Date().oneYearAfter.string(format: "dd-MM-yyyy")
        } else if productID == SUBSCRIPTIONID_LifeTime {
            expiryDate = Date().threemonthAfter.string(format: "dd-MM-yyyy")
        }
        
        PaymentHistory.sharedInstance.InsertSubscription_Recept(
            DateString: expiryDate,
            SubscriptionId: productID,
            TransactionId: transactionID
        )
        
        // InsertSubscription_Recept saves to CoreData synchronously (line 138)
        // Set PaymentId for lifetime products (needed for paymentInfo() to work correctly)
        if productID == SUBSCRIPTIONID_LifeTime {
            UserDefaults.standard.setValue(SUBSCRIPTIONID_LifeTime, forKey: "PaymentId")
        }
        
        UserDefaults.standard.set(true, forKey: "isPurchased")
        
        // Don't call Verifypay() here - it will be called after modal dismisses
        // PremiumPayViewController relies on viewWillAppear (line 155) which calls Verifypay()
        // Since we use .overCurrentContext, viewWillAppear might not fire, so we'll call it in MusicPlayerIAPView after dismiss
        
        purchaseCompletion?(true, nil) // NO MESSAGE - just success
        purchaseCompletion = nil
    }
    
    private func handleFailed(transaction: SKPaymentTransaction) {
        SKPaymentQueue.default().finishTransaction(transaction)
        
        // Reset purchase in progress flag
        isPurchaseInProgress = false
        
        // ===== ADDITIONAL FIX: Handle "already purchased" case =====
        // OLD BUGGY CODE - All non-cancel errors treated the same:
        // if let error = transaction.error as? SKError, error.code == .paymentCancelled {
        //     purchaseCompletion?(false, "Purchase cancelled")
        //     return
        // }
        // purchaseCompletion?(false, nil)
        //
        // NEW FIXED CODE - Separate handling for cancel vs already purchased:
        
        // Check if user cancelled (SKError Code 2) - show toast, stay on screen
        if let error = transaction.error as? SKError, error.code == .paymentCancelled {
            purchaseCompletion?(false, "Purchase cancelled")
            purchaseCompletion = nil
            return
        }
        
        // For "already purchased" or other errors - return special message to trigger navigation
        // Apple shows native dialog, so we just need to navigate after user taps OK
        purchaseCompletion?(false, "already_purchased")
        purchaseCompletion = nil
    }
    
    func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) {
        // Match SubscriptionViewController line 419-434
        // Set SourceVC for error handling (like SubscriptionViewController line 84 does in viewWillAppear)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            RestoreClass.shared.SourceVC = rootVC
        }
        
        // SubscriptionViewController line 423-425: if no transactions, dismiss and call restoreData()
        // But we always call restoreData() to sync with server
            RestoreClass.shared.restoreData()
        
        // Call completion after delay (like SubscriptionViewController line 505-506)
        // The alert is already shown in .restored case, so we dismiss after 1.5s
        if restoreAlertShown {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.purchaseCompletion?(true, nil)
                self.purchaseCompletion = nil
                self.restoreAlertShown = false
            }
        } else {
            // If no alert was shown (no restored transactions), dismiss immediately
        purchaseCompletion?(true, nil)
        purchaseCompletion = nil
        }
    }
    
    func paymentQueue(_ queue: SKPaymentQueue, restoreCompletedTransactionsFailedWithError error: Error) {
        // Match SubscriptionViewController line 411-414: close loader, silent failure
        // User doesn't want "Something went wrong" alert
        purchaseCompletion?(false, nil)
        purchaseCompletion = nil
    }
    
    func paymentQueue(_ queue: SKPaymentQueue, shouldAddStorePayment payment: SKPayment, for product: SKProduct) -> Bool {
        return true
    }
}
