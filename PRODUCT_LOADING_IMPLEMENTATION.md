# Product Loading Implementation

## Overview
Products and prices are now loaded in the splash screen to eliminate loading delays in the IAP view.

## Implementation Details

### 1. Local Product ID Constants (AppConstants.swift)
```swift
// Fallback product IDs when API fails
let LOCAL_SUBSCRIPTIONID_OneYear = "com.mbxapps.mediaplayer.premiumoneyear"
let LOCAL_SUBSCRIPTIONID_One_month = "com.mbxapps.mediaplayer.premiumonemonth"
```

### 2. Product ID Loading Priority (GetAppInfo.swift)

#### CallParams() - Fallback Logic:
1. **API Response** (if available and not empty)
2. **Cached Value** (from previous API response)
3. **Local Constant** (hardcoded fallback)

```swift
// Yearly Product ID
if let cachedYearly = UserDefaults.standard.string(forKey: "sub_identifier_oneyear"), !cachedYearly.isEmpty {
    SUBSCRIPTIONID_OneYear = cachedYearly  // Use cached
} else {
    SUBSCRIPTIONID_OneYear = LOCAL_SUBSCRIPTIONID_OneYear  // Use local
    UserDefaults.standard.set(LOCAL_SUBSCRIPTIONID_OneYear, forKey: "sub_identifier_oneyear")
}
```

#### SaveAppinfo() - Caching API Response:
When API succeeds, product IDs are cached to UserDefaults:
```swift
if !yearlyID.isEmpty {
    UserDefaults.standard.set(yearlyID, forKey: "sub_identifier_oneyear")
}
```

### 3. Singleton StoreManager (StoreManager.swift)

**Key Changes:**
- Single shared instance: `StoreManager.shared`
- Private initializer to prevent multiple instances
- Dynamic product ID array (populated after CallParams)
- Cached prices loaded immediately in init

```swift
static let shared = StoreManager()

private override init() {
    super.init()
    SKPaymentQueue.default().add(self)
    // Load cached prices immediately
    monthlyPrice = Price1  // From UserDefaults
    yearlyPrice = Price2
    lifetimePrice = Price3
    calculateSubtitles()
}
```

### 4. Splash Screen Loading (SplashViewController.swift)

**Flow:**
1. Load product IDs (API > Cache > Local)
2. Fetch products from App Store
3. Cache prices in UserDefaults

```swift
private func loadProductIDsAndPrices() {
    // STEP 1: Load product IDs
    GetAppInfo.shared.CallParams()
    
    // STEP 2: Fetch products
    if NetworkManager.sharedInstance.isConnectedToInternet() {
        if IS_SUBSCRIPTION_ENABLE == 1 {
            StoreManager.shared.fetchProducts()
        }
    }
}
```

### 5. IAP View Optimization (MusicPlayerIAPView.swift)

**Key Changes:**
- Uses shared StoreManager instance: `@ObservedObject private var storeManager = StoreManager.shared`
- Only fetches products if not already cached
- Displays cached prices immediately

```swift
.onAppear {
    // Only fetch if prices not cached
    if storeManager.yearlyPrice.isEmpty || storeManager.monthlyPrice.isEmpty {
        storeManager.fetchProducts()
    } else {
        print("Using cached prices from splash screen")
    }
}
```

## Data Flow

### First App Launch (No Cache, No API)
```
1. Splash Screen
   ├─ CallParams() → Uses LOCAL constants
   ├─ fetchProducts() → Fetches from App Store
   └─ Prices cached to UserDefaults

2. IAP View
   └─ Displays cached prices immediately (no loader)
```

### Subsequent Launches (With Cache, API Available)
```
1. Splash Screen
   ├─ API Response → Updates cache
   ├─ CallParams() → Uses API values
   ├─ fetchProducts() → Fetches latest prices
   └─ Prices updated in UserDefaults

2. IAP View
   └─ Displays cached prices immediately
```

### No Internet (With Cache)
```
1. Splash Screen
   ├─ CallParams() → Uses cached product IDs
   └─ Skip fetchProducts()

2. IAP View
   └─ Displays cached prices from previous session
```

## Cache Keys

### Product IDs (UserDefaults)
- `sub_identifier_oneyear` → Yearly product ID
- `sub_identifier_onemonth` → Monthly product ID
- `sub_identifier_lifetime` → Lifetime product ID

### Prices (UserDefaults)
- `PriceTag1` → Monthly price (e.g., "$2.99")
- `PriceTag2` → Yearly price (e.g., "$19.99")
- `PriceTag3` → Lifetime price (e.g., "$49.99")

## Benefits

1. **No Loading Delay**: Prices displayed immediately in IAP view
2. **Offline Support**: Works without internet using cached data
3. **Fallback Safety**: Local constants ensure app always works
4. **Single Source of Truth**: One StoreManager instance for entire app
5. **Efficient**: Products fetched once in splash, reused everywhere

## Testing Scenarios

### Test 1: First Install (No Cache, No Internet)
- ✅ Uses local product IDs
- ✅ Shows "Loading..." in IAP view
- ✅ Caches data when internet available

### Test 2: First Install (No Cache, With Internet)
- ✅ Uses local product IDs initially
- ✅ Fetches products in splash
- ✅ IAP view shows cached prices immediately

### Test 3: Subsequent Launch (With Cache, With Internet)
- ✅ Uses cached product IDs
- ✅ Updates prices in background
- ✅ IAP view shows cached prices immediately

### Test 4: Subsequent Launch (With Cache, No Internet)
- ✅ Uses cached product IDs
- ✅ Uses cached prices
- ✅ IAP view works offline

## Important Notes

1. **Single StoreManager Instance**: Only `StoreManager.shared` should be used throughout the app
2. **Payment Queue Observer**: Only one observer (the shared instance) handles all transactions
3. **Cache Persistence**: UserDefaults cache persists across app launches
4. **API Priority**: API response always takes priority over cache when available
5. **Local Constants**: Hardcoded product IDs ensure app never breaks

## Troubleshooting

### Issue: Prices not showing in IAP view
**Solution**: Check if products were fetched in splash screen. Look for log: "✅ Product IDs loaded"

### Issue: Wrong product IDs
**Solution**: Clear UserDefaults cache and restart app to use local constants

### Issue: Duplicate payment observers
**Solution**: Ensure only `StoreManager.shared` is used, never create new instances

### Issue: Prices not updating
**Solution**: Check internet connection. Prices update in background on each app launch
