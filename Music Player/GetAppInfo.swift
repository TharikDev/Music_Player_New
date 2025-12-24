//
//  GetAppInfo.swift
//  Audio Bible
//
//  Created by ajayprasanth on 28/04/23.
//

import UIKit


class GetAppInfo: NSObject {
    
    public static let shared = GetAppInfo()
    
    var identifier:[String] = []
    var item_1:[Int] = []
    var value:[Int] = []
    
    
    
    
    func SaveAppinfo(resultDictionary: Dictionary<String, AnyObject>) {
                
        
         let bibleApdata = resultDictionary["data"] as! Dictionary<String, AnyObject>
         let bible_audio_info = bibleApdata["bible_audio_info"]! as! Dictionary<String,AnyObject>
        
        
         UserDefaults.standard.set(bible_audio_info.stringValueForKey("audio_basepath"), forKey: "audio_basepath")
         UserDefaults.standard.set(bible_audio_info.stringValueForKey("audio_basepath_type"), forKey: "audio_basepath_type")
         UserDefaults.standard.set(bible_audio_info.stringValueForKey("is_show_mp3_audio"), forKey: "is_show_mp3_audio")
         UserDefaults.standard.set(bible_audio_info.stringValueForKey("text_to_speech_identifier_ios"), forKey: "text_to_speech_identifier_ios")
         UserDefaults.standard.set(bible_audio_info.stringValueForKey("text_to_speech_language_code_ios"), forKey: "text_to_speech_language_code_ios")
         UserDefaults.standard.set(bible_audio_info.stringValueForKey("is_text_to_speech_available_ios"), forKey: "is_text_to_speech_available_ios")
        
    
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_Type"), forKey: "ads_Type")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_facebook_banner_id_ios"), forKey: "ads_facebook_banner_id_ios")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_facebook_interstitial_id_ios"), forKey: "ads_facebook_interstitial_id_ios")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_google_banner_id_ios"), forKey: "ads_google_banner_id_ios")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_google_interstitial_id_ios"), forKey: "ads_google_interstitial_id_ios")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_google_native_id_ios"), forKey: "ads_google_native_id_ios")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_google_openApp_id_ios"), forKey: "ads_google_openApp_id_ios")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_google_reward_id_ios"), forKey: "ads_google_reward_id_ios")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_google_reward_interstitial_id_ios"), forKey: "ads_google_reward_interstitial_id_ios")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_duration"), forKey: "ads_duration")
        
        
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_network_1_field_1_ios"), forKey: "ads_network_1_field_1_ios")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("ads_network_1_field_2_ios"), forKey: "ads_network_1_field_2_ios")
    
            
         UserDefaults.standard.set(bibleApdata.stringValueForKey("app_name"), forKey: "app_name")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("app_shareapp_link"), forKey: "app_shareapp_link")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("app_theme_color"), forKey: "app_theme_color")
         
         UserDefaults.standard.set(bibleApdata.stringValueForKey("book_ads_status"), forKey: "book_ads_status")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("book_ads_app_id"), forKey: "book_ads_app_id")
        
         UserDefaults.standard.set(bibleApdata.stringValueForKey("feedback_email"), forKey: "feedback_email")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("image_app_id"), forKey: "image_app_id")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("is_multicategory_available"), forKey: "is_multicategory_available")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("is_notification_available"), forKey: "is_notification_available")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("is_image_available"), forKey: "is_image_available")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("is_quote_available"), forKey: "is_quote_available")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("is_subscription_enabled"), forKey: "is_subscription_enabled")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("is_video_available"), forKey: "is_video_available")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("language_code"), forKey: "language_code")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("language_name"), forKey: "language_name")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("push_appid"), forKey: "push_appid")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("quiz_cat_id"), forKey: "quiz_cat_id")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("quote_app_id"), forKey: "quote_app_id")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("short_lang_code"), forKey: "short_lang_code")
        
        
         UserDefaults.standard.set(bibleApdata.stringValueForKey("show_interstitial_row"), forKey: "show_interstitial_row")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("show_native_ads_row"), forKey: "show_native_ads_row")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("sub_identifier_three_month"), forKey: "sub_identifier_three_month")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("sub_identifier_six_month"), forKey: "sub_identifier_six_month")
        
        
         // Cache product IDs from API (will be used in CallParams)
         let yearlyID = bibleApdata.stringValueForKey("sub_identifier_oneyear")
         let monthlyID = bibleApdata.stringValueForKey("sub_identifier_onemonth")
         let lifetimeID = bibleApdata.stringValueForKey("sub_identifier_lifetime")
         
         if !yearlyID.isEmpty {
             UserDefaults.standard.set(yearlyID, forKey: "sub_identifier_oneyear")
         }
         if !monthlyID.isEmpty {
             UserDefaults.standard.set(monthlyID, forKey: "sub_identifier_onemonth")
         }
         if !lifetimeID.isEmpty {
             UserDefaults.standard.set(lifetimeID, forKey: "sub_identifier_lifetime")
         }
        
        
         UserDefaults.standard.set(bibleApdata.stringValueForKey("sub_identifier_1_year_auto_renewable_value"), forKey: "sub_identifier_1_year_auto_renewable_value")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("sub_identifier_lifetime_value"), forKey: "sub_identifier_lifetime_value")

        
        UserDefaults.standard.set(bibleApdata.stringValueForKey("sub_identifier_onemonth_value"), forKey: "sub_identifier_onemonth_value")
             
        
         UserDefaults.standard.set(bibleApdata.stringValueForKey("sub_sharedsecret"), forKey: "sub_sharedsecret")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("verse_editor_app_id"), forKey: "verse_editor_app_id")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("video_app_id"), forKey: "video_app_id")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("wallpaper_cat_id"), forKey: "wallpaper_cat_id")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("app_type_version"), forKey: "app_type_version")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("offer_count"), forKey: "offer_count")
         UserDefaults.standard.set(bibleApdata.stringValueForKey("offer_days"), forKey: "offer_days")
        
        // Parse exit offer data from sub_fields array
        if let subFields = bibleApdata["sub_fields"] as? [[String: AnyObject]] {
            print("🔍 [GetAppInfo] Parsing sub_fields array, found \(subFields.count) items:")
            
            for (index, subscription) in subFields.enumerated() {
                let fieldNum = subscription.stringValueForKey("field_num")
                let identifier = subscription.stringValueForKey("identifier")
                let item1 = subscription.stringValueForKey("item_1")
                let value = subscription.stringValueForKey("value")
                
                print("   [\(index)] field_num: '\(fieldNum)' | identifier: '\(identifier)' | item_1: '\(item1)' | value: '\(value)'")
                
                // Check for field_num 9 or 10 for exit offer
                // Also check if identifier contains "exitoffer" or if item_1 is "Lifetime" with a value
                if fieldNum == "9" || fieldNum == "10" {
                    let item2 = subscription.stringValueForKey("item_2")
                    
                    // Save the exit offer data
                    UserDefaults.standard.set(identifier, forKey: "sub_identifier_exit_offer")
                    UserDefaults.standard.set(value, forKey: "sub_identifier_exit_offer_value")
                    UserDefaults.standard.set(item1, forKey: "sub_identifier_exit_offer_item1")
                    UserDefaults.standard.set(item2, forKey: "sub_identifier_exit_offer_item2")
                    
                    print("✅ [GetAppInfo] EXIT OFFER PARSED FROM API:")
                    print("   → field_num: '\(fieldNum)'")
                    print("   → identifier: '\(identifier)'")
                    print("   → item_1: '\(item1)'")
                    print("   → item_2: '\(item2)'")
                    print("   → value: '\(value)'")
                    
                    // Validation check
                    if identifier.isEmpty {
                        print("   ⚠️  WARNING: Exit offer identifier is EMPTY!")
                    } else if !identifier.contains("exitoffer") && !identifier.contains("offer") {
                        print("   ⚠️  WARNING: Exit offer identifier '\(identifier)' does not contain 'exitoffer' or 'offer'")
                        print("   ⚠️  Make sure this is the correct special offer product ID in App Store Connect!")
                    }
                    
                    break
                }
            }
        } else {
            print("⚠️ [GetAppInfo] sub_fields array not found in API response")
        }
        
        
    }
    
    
    
    func CallParams() {

        
        wallpaper_id = UserDefaults.standard.string(forKey: "wallpaper_cat_id") ?? "177"
        quote_Id = UserDefaults.standard.string(forKey: "quote_app_id") ?? "8"
                
        is_quote_available = UserDefaults.standard.string(forKey: "is_quote_available") ?? ""
        is_image_available = UserDefaults.standard.string(forKey: "is_image_available") ?? ""
        verse_editor_app_id = UserDefaults.standard.string(forKey: "verse_editor_app_id") ?? ""
        
        
        
        // Load product IDs with fallback: API > Cache > Local constants
        // Yearly
        if let cachedYearly = UserDefaults.standard.string(forKey: "sub_identifier_oneyear"), !cachedYearly.isEmpty {
            SUBSCRIPTIONID_OneYear = cachedYearly
        } else {
            SUBSCRIPTIONID_OneYear = LOCAL_SUBSCRIPTIONID_OneYear
            // Cache local value for next time
            UserDefaults.standard.set(LOCAL_SUBSCRIPTIONID_OneYear, forKey: "sub_identifier_oneyear")
        }
        
        // Monthly
        if let cachedMonthly = UserDefaults.standard.string(forKey: "sub_identifier_onemonth"), !cachedMonthly.isEmpty {
            SUBSCRIPTIONID_One_month = cachedMonthly
        } else {
            SUBSCRIPTIONID_One_month = LOCAL_SUBSCRIPTIONID_One_month
            // Cache local value for next time
            UserDefaults.standard.set(LOCAL_SUBSCRIPTIONID_One_month, forKey: "sub_identifier_onemonth")
        }
        
        SUBSCRIPTIONID_LifeTime = UserDefaults.standard.string(forKey: "sub_identifier_lifetime") ?? ""
        SUBSCRIPTIONID_ExitOffer = UserDefaults.standard.string(forKey: "sub_identifier_exit_offer") ?? ""
        SHARED_SECRET = UserDefaults.standard.string(forKey: "sub_sharedsecret") ?? ""
        
        
        

//         // Google Ads
        GOOGLE_BANNER_ADS = UserDefaults.standard.string(forKey: "ads_google_banner_id_ios") ?? ""
        GOOGLE_ADS_INTERSTITIAL_ID = UserDefaults.standard.string(forKey: "ads_google_interstitial_id_ios") ?? ""
        GOOGLE_ADS_APP_OPEN = UserDefaults.standard.string(forKey: "ads_google_openApp_id_ios") ?? ""
        GOOGLE_ADS_REWARDED = UserDefaults.standard.string(forKey: "ads_google_reward_id_ios") ?? ""
        GOOGLE_NATIVE_AD_ID = UserDefaults.standard.string(forKey: "ads_google_native_id_ios") ?? ""
        GOOGLE_REWARD_INTERSTITIAL_ID = UserDefaults.standard.string(forKey: "ads_google_reward_interstitial_id_ios") ?? ""
        
        
        IRONSOURCE_KEY = UserDefaults.standard.string(forKey: "ads_network_1_field_1_ios") ?? ""
        

        // FaceBook
        ads_facebook_interstitial_id_ios = UserDefaults.standard.string(forKey: "ads_facebook_interstitial_id_ios") ?? ""
        ads_facebook_banner_id_ios = UserDefaults.standard.string(forKey: "ads_facebook_banner_id_ios") ?? ""
        ads_facebook_app_id_ios = UserDefaults.standard.string(forKey: "ads_facebook_app_id_ios") ?? ""

        
        
        ads_network_1_field_2_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_2_ios") ?? ""
        ads_network_1_field_3_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_3_ios") ?? ""
        ads_network_1_field_4_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_4_ios") ?? ""
        ads_network_1_field_5_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_5_ios") ?? ""
        ads_network_1_field_6_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_6_ios") ?? ""
        ads_network_2_field_1_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_1_ios") ?? ""
        ads_network_2_field_2_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_2_ios") ?? ""
        ads_network_2_field_3_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_3_ios") ?? ""
        ads_network_2_field_4_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_4_ios") ?? ""
        ads_network_2_field_5_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_5_ios") ?? ""
        ads_network_2_field_6_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_6_ios") ?? ""

        
        ads_duration = UserDefaults.standard.integer(forKey: "ads_duration")

            
        // MARK: APP CONFIGS
        
        
        offer_count = UserDefaults.standard.string(forKey: "offer_count") ?? ""
        app_shareapp_link = UserDefaults.standard.string(forKey: "app_shareapp_link") ?? ""
        app_theme_color = UserDefaults.standard.string(forKey: "app_theme_color") ?? ""
        app_type_version = UserDefaults.standard.string(forKey: "app_type_version") ?? ""
        FEEDBACKMAIL = UserDefaults.standard.string(forKey: "feedback_email") ?? ""
        image_app_id = UserDefaults.standard.string(forKey: "image_app_id") ?? ""
        is_image_available = UserDefaults.standard.string(forKey: "is_image_available") ?? ""
        is_multicategory_available = UserDefaults.standard.string(forKey: "is_multicategory_available") ?? ""
        is_notification_available = UserDefaults.standard.string(forKey: "is_notification_available") ?? ""
        is_quote_available = UserDefaults.standard.string(forKey: "is_quote_available") ?? ""
        is_subscription_enabled = UserDefaults.standard.string(forKey: "is_subscription_enabled") ?? ""
        is_video_available = UserDefaults.standard.string(forKey: "is_video_available") ?? ""
        language_code = UserDefaults.standard.string(forKey: "language_code") ?? ""
        language_name = UserDefaults.standard.string(forKey: "language_name") ?? ""
        push_appid = UserDefaults.standard.string(forKey: "push_appid") ?? ""
        quiz_cat_id = UserDefaults.standard.string(forKey: "quiz_cat_id") ?? ""
        quote_app_id = UserDefaults.standard.string(forKey: "quote_app_id") ?? ""
        short_lang_code = UserDefaults.standard.string(forKey: "short_lang_code") ?? ""
        show_interstitial_row = UserDefaults.standard.integer(forKey: "show_interstitial_row")
        show_native_ads_row = UserDefaults.standard.integer(forKey: "show_native_ads_row")
        sub_identifier_lifetime = UserDefaults.standard.string(forKey: "sub_identifier_three_month") ?? ""
        sub_identifier_oneyear = UserDefaults.standard.string(forKey: "sub_identifier_oneyear") ?? ""
        sub_sharedsecret = UserDefaults.standard.string(forKey: "sub_sharedsecret") ?? ""
        verse_editor_app_id = UserDefaults.standard.string(forKey: "verse_editor_app_id") ?? ""
        video_app_id = UserDefaults.standard.string(forKey: "video_app_id") ?? ""
        wallpaper_cat_id = UserDefaults.standard.string(forKey: "wallpaper_cat_id") ?? ""
        
        
        
        ADS_TYPE = UserDefaults.standard.integer(forKey: "ads_Type")
        
        
        
        API_MAIN = UserDefaults.standard.string(forKey: "audio_basepath") ?? ""
        primaryLanguage  = UserDefaults.standard.string(forKey: "text_to_speech_language_code_ios") ?? ""
       
       
        TSDefaultlanguage = UserDefaults.standard.string(forKey: "text_to_speech_identifier_ios") ?? ""
        app_Audio_path = UserDefaults.standard.string(forKey: "audio_basepath") ?? ""
        Audio_path_Type = UserDefaults.standard.string(forKey: "audio_basepath_type") ?? ""
        
         
        sub_identifier_oneyear_value = UserDefaults.standard.string(forKey: "sub_identifier_1_year_auto_renewable_value") ?? "50"
        sub_identifier_lifetime_value = UserDefaults.standard.string(forKey: "sub_identifier_lifetime_value") ?? "80"
        sub_identifier_onemonth_value = UserDefaults.standard.string(forKey: "sub_identifier_onemonth_value") ?? "30"
        sub_identifier_exit_offer_value = UserDefaults.standard.string(forKey: "sub_identifier_exit_offer_value") ?? ""
        sub_identifier_exit_offer_item1 = UserDefaults.standard.string(forKey: "sub_identifier_exit_offer_item1") ?? ""
        sub_identifier_exit_offer_item2 = UserDefaults.standard.string(forKey: "sub_identifier_exit_offer_item2") ?? ""
        
        print("📋 [GetAppInfo] CallParams() - Exit offer values loaded:")
        print("   → sub_identifier_exit_offer: '\(SUBSCRIPTIONID_ExitOffer)'")
        print("   → sub_identifier_exit_offer_value: '\(sub_identifier_exit_offer_value)'")
        print("   → sub_identifier_exit_offer_item1: '\(sub_identifier_exit_offer_item1)'")
        print("   → sub_identifier_exit_offer_item2: '\(sub_identifier_exit_offer_item2)'")
        
        
        
        AppOpenAdManager.shared.loadAd()
        
    }

    
  
    
    
    
}



