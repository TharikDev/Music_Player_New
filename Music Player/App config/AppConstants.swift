//
//  AppConstants.swift
//  Music Player
//
//  Created by ajayprasanth on 02/11/23.
//

import UIKit




#if DEBUG

    let API_VERIFY_RECEIPT = "https://sandbox.itunes.apple.com/verifyReceipt"
    let developerMode = "0"

//   MARK: DEVELOPEMENT

    let APP_LINK = "https://itunes.apple.com/app/id\(APPLE_ID)"
    let APPMODE = "0"

#else

    let API_VERIFY_RECEIPT = "https://buy.itunes.apple.com/verifyReceipt"
    let developerMode = "1"

// MARK: PRODUCTION

let APP_LINK = "https://itunes.apple.com/app/id\(APPLE_ID)"
let APPMODE = "1"


#endif


//var GOOGLE_ADS_APP_OPEN = "" //"ca-app-pub-3940256099942544/9257395921"
//var GOOGLE_ADOPTIVE_BANNER_ADS = "" //"ca-app-pub-3940256099942544/9214589741"
//var GOOGLE_BANNER_ADS = "" //"ca-app-pub-3940256099942544/6300978111"
//var GOOGLE_ADS_INTERSTITIAL_ID  = "" //"ca-app-pub-3940256099942544/1033173712"
//var GOOGLE_ADS_REWARDED = "" //"ca-app-pub-3940256099942544/5224354917"
//var GOOGLE_NATIVE_AD_ID  = ""// "ca-app-pub-3940256099942544/2247696110"


var GOOGLE_ADS_APP_OPEN = ""
var GOOGLE_ADOPTIVE_BANNER_ADS = ""
var GOOGLE_BANNER_ADS = ""
var GOOGLE_ADS_INTERSTITIAL_ID  = ""
var GOOGLE_ADS_REWARDED = ""
var GOOGLE_NATIVE_AD_ID  = ""
var GOOGLE_REWARD_INTERSTITIAL_ID = ""


// MARK: - IRON SOURC
var IRONSOURCE_KEY = ""



var SUBSCRIPTIONID_OneYear = ""
var SUBSCRIPTIONID_One_month = ""
var SUBSCRIPTIONID_LifeTime = ""
var SUBSCRIPTIONID_ExitOffer = ""

var SHARED_SECRET = ""
var IS_SUBSCRIPTION_ENABLE = 1

// MARK: - Local Product IDs (Fallback when API fails)
let LOCAL_SUBSCRIPTIONID_OneYear = "com.mbxapps.mediaplayer.premiumoneyear"
let LOCAL_SUBSCRIPTIONID_One_month = "com.mbxapps.mediaplayer.premiumonemonth"




// MARK: - OTHER LINKS
let PrivacyURL = "https://marberx.com/apps_privacy_policy.html"
let TermsURL = "https://marberx.com/apps_terms_conditions.html"
let feedback_form = "https://bibleoffice.com/m_feedback/API/feedback_form/index.php"

let survey_form = "https://bibleoffice.com/survey/webservice/survey_form/index.php"




let moreLink  = "https://apps.apple.com/us/developer/marberx/id1705194895"
let FAQ = "https://bibleoffice.com/biblefaq.html"
let IMAGECATEGORY = "https://savefbk.com/media_gallery/API/bible_app_v2/main_list/get_image_cat_list_by_app_id"
let POST_SUBSCRIPTION_RECEIPT_DATA = "https://bibleoffice.com/BibleReplications/dev/v1/API/v2/Subscription/insert"
let GET_SUBSCRIPTION_RECEPT_DATA = "https://bibleoffice.com/BibleReplications/dev/v1/API/v2/Subscription/getReceipt_data"


let IMAGEGALLERY_API = "https://savefbk.com/media_gallery/API/bible_app_v2/main_list/get_image_list_by_cat_id"
let QUOTEGALLERY_API = "https://savefbk.com/media_gallery/API/bible_app_v2/main_list/get_quote_list_by_cat_id"
let GETMOREAPPLIST = "https://bibleoffice.com/BibleReplications/dev/v1/API/getMoreAppList.php"

let SUBSCRIPTION_GETRECREPT = "https://bibleoffice.com/BibleReplications/dev/v1/API/v2/Subscription/getReceipt_data"
let SUBSCRIPTION_INSERT = "https://bibleoffice.com/BibleReplications/dev/v1/API/v2/Subscription/insert"


var kStoryboardMainIphone = UIStoryboard(name: "Main", bundle: nil)



let kIpad = UIDevice.current.userInterfaceIdiom == .pad
let kIphone = UIDevice.current.userInterfaceIdiom == .phone
let deviceIdiom = UIScreen.main.traitCollection.userInterfaceIdiom
let CurrentIdiom = UIDevice.current.userInterfaceIdiom



let StatusbarHeight = UIApplication.shared.statusBarFrame.size.height
let screenSize: CGSize = UIScreen.main.bounds.size
let ScreenWidth = UIScreen.main.bounds.width
let ScreenHeight = UIScreen.main.bounds.height


var isIpad:Bool = true


var ALLFOLDER:[String] = []
var ALLFILES:[URL] = []
var FolderName:String = ""

var AllSongInfo:[SongInfo] = []
var AllCutSongInfo:[SongInfo] = []
var CurrentPlaylist:[SongInfo] = []
var CurrentAudioIndes:Int = 0
var UnShuffeldPlaylist:[SongInfo] = []

var ShuffelStatus:String = "shuffleDisable"


var ALLFOLDERNAME:[String] = []


var ALLAUDIOFORMAT = [".aa", ".aac", ".aax", ".act", ".aiff", ".alac", ".amr", ".ape", ".au", ".awb", ".dss", ".dvf", ".flac", ".gsm", ".iklax", ".ivs", ".m4a", ".m4b", ".m4p", ".mmf", ".movpkg", ".mp3", ".mpc", ".msv", ".nmf", ".ogg", ".oga", ".mogg", ".opus", ".ra ", ".rm", ".raw", ".rf64", ".sln", ".tta", ".voc", ".vox", ".wav", ".wma", ".wv", ".webm", ".8svx", ".cda", ".wav"]

let CDAllPlayList = "AllPlayList"
let CDPlaylist = "PlaylistName"
let CDFavorite = "Favorite"
let CDMoreAppApi = "MoreAppApi"
let CDPaymentdateAPI = "Paymentdate"
let CDMoreBookApi = "MoreBookApi"





var PrimaryColor = UserDefaults.standard.color(forKey: "PrimaryColor") ?? UIColor(red: 220.0 / 255.0, green: 56.0 / 255.0, blue: 113.0 / 255.0, alpha: 1.0)
let GrayColor = UIColor(red: 238.0 / 255.0, green: 236.0 / 255.0, blue: 237.0 / 255.0, alpha: 1.0) // EEECED


let GET_APP_INFO =  "https://bibleoffice.com/BibleReplications/dev/v1/API/getAppInfo.php"                     // get app
let SUBSCRIPTION_API = "https://bibleoffice.com/BibleReplications/dev/v1/API/v2/Subscription/insert"



let Country_code  = Locale.current.regionCode! as String
let language = Locale.current.languageCode! as String
let Udid  = UIDevice.current.identifierForVendor!.uuidString
let deviceVersion =  UIDevice.current.systemVersion
let appVersion  = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as! String
let devicename  = UIDevice.modelName
let platform  = UIDevice.current.systemName
let bundleID = Bundle.main.bundleIdentifier! as String
let dev_id_type = "iOS" as String
var Subscription_Status = "1"
var wallpaper_id = "177"
var quote_Id = "177"
var NightModeStatus = "0"




var ads_duration = UserDefaults.standard.integer(forKey: "ads_duration")


 // Google Ads
var ads_google_banner_id_ios = UserDefaults.standard.string(forKey: "ads_google_banner_id_ios") ?? ""
var ads_google_interstitial_id_ios = UserDefaults.standard.string(forKey: "ads_google_interstitial_id_ios") ?? ""
var ads_google_native_id_ios = UserDefaults.standard.string(forKey: "ads_google_native_id_ios") ?? ""
var ads_google_openApp_id_ios = UserDefaults.standard.string(forKey: "ads_google_openApp_id_ios") ?? ""
var ads_google_reward_id_ios = UserDefaults.standard.string(forKey: "ads_google_reward_id_ios") ?? ""



// FaceBook
var ads_facebook_interstitial_id_ios = UserDefaults.standard.string(forKey: "ads_facebook_interstitial_id_ios") ?? ""
var ads_facebook_banner_id_ios = UserDefaults.standard.string(forKey: "ads_facebook_banner_id_ios") ?? ""
var ads_facebook_app_id_ios = UserDefaults.standard.string(forKey: "ads_facebook_app_id_ios") ?? ""


var ads_network_1_field_1_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_1_ios") ?? ""
var ads_network_1_field_2_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_2_ios") ?? ""
var ads_network_1_field_3_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_3_ios") ?? ""
var ads_network_1_field_4_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_4_ios") ?? ""
var ads_network_1_field_5_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_5_ios") ?? ""
var ads_network_1_field_6_ios = UserDefaults.standard.string(forKey: "ads_network_1_field_6_ios") ?? ""
var ads_network_2_field_1_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_1_ios") ?? ""
var ads_network_2_field_2_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_2_ios") ?? ""
var ads_network_2_field_3_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_3_ios") ?? ""
var ads_network_2_field_4_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_4_ios") ?? ""
var ads_network_2_field_5_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_5_ios") ?? ""
var ads_network_2_field_6_ios = UserDefaults.standard.string(forKey: "ads_network_2_field_6_ios") ?? ""



var ADS_TYPE = 5
var API_MAIN = ""

// MARK: APP CONFIGS


var offer_enabled = UserDefaults.standard.string(forKey: "offer_enabled") ?? ""
var offer_days = UserDefaults.standard.string(forKey: "offer_days") ?? "9"
var offer_count = UserDefaults.standard.string(forKey: "offer_count") ?? "100"

var book_ads_status = UserDefaults.standard.integer(forKey: "book_ads_status")
var book_ads_app_id = UserDefaults.standard.integer(forKey: "book_ads_app_id")

var app_shareapp_link = UserDefaults.standard.string(forKey: "app_shareapp_link") ?? ""
var app_theme_color = UserDefaults.standard.string(forKey: "app_theme_color") ?? ""
var app_type_version = UserDefaults.standard.string(forKey: "app_type_version") ?? ""

var image_app_id = UserDefaults.standard.string(forKey: "image_app_id") ?? ""
var is_image_available = UserDefaults.standard.string(forKey: "is_image_available") ?? ""
var is_multicategory_available = UserDefaults.standard.string(forKey: "is_multicategory_available") ?? ""
var is_notification_available = UserDefaults.standard.string(forKey: "is_notification_available") ?? ""
var is_quote_available = UserDefaults.standard.string(forKey: "is_quote_available") ?? ""
var is_subscription_enabled = UserDefaults.standard.string(forKey: "is_subscription_enabled") ?? ""
var is_video_available = UserDefaults.standard.string(forKey: "is_video_available") ?? ""
var language_code = UserDefaults.standard.string(forKey: "language_code") ?? ""
var language_name = UserDefaults.standard.string(forKey: "language_name") ?? ""
var push_appid = UserDefaults.standard.string(forKey: "push_appid") ?? ""
var quiz_cat_id = UserDefaults.standard.string(forKey: "quiz_cat_id") ?? ""
var quote_app_id = UserDefaults.standard.string(forKey: "quote_app_id") ?? ""
var short_lang_code = UserDefaults.standard.string(forKey: "short_lang_code") ?? ""
var show_interstitial_row = UserDefaults.standard.integer(forKey: "show_interstitial_row")
var show_native_ads_row = UserDefaults.standard.integer(forKey: "show_native_ads_row")
var sub_identifier_lifetime = UserDefaults.standard.string(forKey: "sub_identifier_lifetime") ?? ""
var sub_identifier_oneyear = UserDefaults.standard.string(forKey: "sub_identifier_oneyear") ?? ""
var sub_sharedsecret = UserDefaults.standard.string(forKey: "sub_sharedsecret") ?? ""
var verse_editor_app_id = UserDefaults.standard.string(forKey: "verse_editor_app_id") ?? ""
var video_app_id = UserDefaults.standard.string(forKey: "video_app_id") ?? ""
var wallpaper_cat_id = UserDefaults.standard.string(forKey: "wallpaper_cat_id") ?? ""


var sub_identifier_oneyear_value = UserDefaults.standard.string(forKey: "sub_identifier_oneyear_value") ?? ""
var sub_identifier_lifetime_value = UserDefaults.standard.string(forKey: "sub_identifier_lifetime_value") ?? ""
var sub_identifier_onemonth_value = UserDefaults.standard.string(forKey: "sub_identifier_onemonth_value") ?? ""
var sub_identifier_exit_offer_value = UserDefaults.standard.string(forKey: "sub_identifier_exit_offer_value") ?? ""
var sub_identifier_exit_offer_item1 = UserDefaults.standard.string(forKey: "sub_identifier_exit_offer_item1") ?? ""
var sub_identifier_exit_offer_item2 = UserDefaults.standard.string(forKey: "sub_identifier_exit_offer_item2") ?? ""


// Audio info
var app_Audio_path = UserDefaults.standard.string(forKey: "audio_basepath") ?? ""
var Audio_path_Type = UserDefaults.standard.string(forKey: "audio_basepath_type") ?? ""


var SleepSwitch = UserDefaults.standard.bool(forKey: "SleepSwitch")
var SpeedSelected = "1.00x"


var AlertTitle:Array<String> = []
var AlertContent:Array<String> = []
