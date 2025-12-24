# Quick Reference - Product Loading

## What Was Changed

### 1. AppConstants.swift
✅ Added local product ID constants as fallback

### 2. GetAppInfo.swift
✅ Modified `CallParams()` to use priority: API > Cache > Local
✅ Modified `SaveAppinfo()` to cache API response

### 3. StoreManager.swift
✅ Made singleton with `static let shared`
✅ Changed init to `private override init()`
✅ Made `productIDArray` dynamic (computed property)
✅ Loads cached prices immediately in init

### 4. SplashViewController.swift
✅ Loads product IDs first with `CallParams()`
✅ Fetches products using `StoreManager.shared`
✅ Caches prices in UserDefaults

### 5. MusicPlayerIAPView.swift
✅ Changed from `@StateObject` to `@ObservedObject`
✅ Uses `StoreManager.shared` instead of new instance
✅ Only fetches products if not already cached

## How It Works

```
App Launch
    ↓
Splash Screen
    ├─ Load Product IDs (API > Cache > Local)
    ├─ Fetch Products from App Store
    └─ Cache Prices in UserDefaults
    ↓
IAP View Opens
    └─ Display Cached Prices (NO LOADING DELAY)
```

## Priority System

### Product IDs
1. **API Response** (from GetAppInfo API)
2. **Cached Value** (from previous API call)
3. **Local Constant** (hardcoded fallback)

### Prices
1. **App Store** (fetched in splash screen)
2. **Cached** (from previous session)
3. **Empty** (shows loading if no cache)

## Key Files Modified

| File | What Changed |
|------|-------------|
| `AppConstants.swift` | Added `LOCAL_SUBSCRIPTIONID_OneYear` and `LOCAL_SUBSCRIPTIONID_One_month` |
| `GetAppInfo.swift` | Updated `CallParams()` with fallback logic |
| `StoreManager.swift` | Made singleton, private init, dynamic product array |
| `SplashViewController.swift` | Added `loadProductIDsAndPrices()` method |
| `MusicPlayerIAPView.swift` | Uses shared instance, checks cache before fetching |

## Testing Checklist

- [ ] First install without internet → Uses local constants
- [ ] First install with internet → Fetches and caches products
- [ ] Subsequent launch with internet → Updates cache
- [ ] Subsequent launch without internet → Uses cached data
- [ ] IAP view shows prices immediately (no loader)
- [ ] Prices update in background on each launch

## Important Rules

1. **NEVER** create new `StoreManager()` instances
2. **ALWAYS** use `StoreManager.shared`
3. **NEVER** modify local constants after release
4. **ALWAYS** test with and without internet

## Local Product IDs (Fallback)

```swift
Yearly:  com.mbxapps.mediaplayer.premiumoneyear
Monthly: com.mbxapps.mediaplayer.premiumonemonth
```

These are used when:
- First app launch
- API fails
- No cached data available

## Cache Keys

```swift
Product IDs:
- sub_identifier_oneyear
- sub_identifier_onemonth
- sub_identifier_lifetime

Prices:
- PriceTag1 (Monthly)
- PriceTag2 (Yearly)
- PriceTag3 (Lifetime)
```

## Console Logs to Look For

```
✅ Success Logs:
📱 [Splash] Starting product loading...
   ✅ Product IDs loaded: Yearly=..., Monthly=...
   🔄 Fetching products from App Store...
📱 [IAP View] Using cached prices from splash screen

⚠️ Warning Logs:
⚠️ [Splash] No internet - using cached prices
📱 [IAP View] Prices not cached, fetching products...
```

## Summary

**Before**: IAP view created new StoreManager, fetched products, showed loader
**After**: Splash loads products, IAP view uses cached data, no loader

**Result**: Instant price display, better UX, offline support
