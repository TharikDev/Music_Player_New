//
//  AppDelegate.swift
//  Music Player
//
//  Created by ajayprasanth on 31/01/24.
//

import UIKit
import CoreData
import IQKeyboardManager
import AVFoundation
import Firebase


@main
class AppDelegate: UIResponder, UIApplicationDelegate {



    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        IQKeyboardManager.shared().isEnabled = true
        FirebaseApp.configure()
        
        

//        if UserDefaults.standard.string(forKey: "AppOpenFirst") ?? "0" == "0" {
//            NotificationConfig.shared.initNotification()
//        }
        
        
        if UserDefaults.standard.bool(forKey: "NotificationEnable") {
            NotificationConfig.shared.updateNotification()
        }
        
        if UserDefaults.standard.bool(forKey: "SleepSwitch") {
            SleepTime.sharedInstance.startOtpTimer()
            SleepSwitch = true
        }

        
         
        
        
//        do
//               {
//                   try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers, .allowAirPlay])
////                   try AVAudioSession.sharedInstance().setCategory(AVAudioSession.Category.playback)
//                   try AVAudioSession.sharedInstance().setActive(true)
//               }
//               catch
//               {
//                   print(error)
//               }
        
        
        let session = AVAudioSession.sharedInstance()
        do{
            try session.setActive(true)
            try session.setCategory(.playback, mode: .default,  options: [.mixWithOthers])
        } catch{
            print(error.localizedDescription)
        }
        
        
        
//        do {
//            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
//            }
//            catch {
//                print(error.localizedDescription)
//            }
//        
//        
//        do{
//            try AVAudioSession.sharedInstance().setActive(true)
//        } catch {
//            print(error.localizedDescription)
//        }
        
        
        
        
        
//        do {
//            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: .allowAirPlay)
//            print("Playback OK")
//            try AVAudioSession.sharedInstance().setActive(true)
//            print("Session is Active")
//        } catch {
//            print("error :",error.localizedDescription)
//        }

        
        
        
        
               // This will enable to show nowplaying controls on lock screen
               application.beginReceivingRemoteControlEvents()
        
        
        
        
    
        
        if UserDefaults.standard.string(forKey: "AppOpenFirst") ?? "0" == "1" {
            self.app_INfo()
        } else {
            self.app_INfo()
        }
        
        
        
        return true
    }
    
  
        

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    // MARK: - Core Data stack

    lazy var persistentContainer: NSPersistentContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it. This property is optional since there are legitimate
         error conditions that could cause the creation of the store to fail.
        */
        let container = NSPersistentContainer(name: "Music_Player")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                 
                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    // MARK: - Core Data Saving support

    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }

}



extension AppDelegate {
    
    func app_INfo() {
        
     let dic:Dictionary<String, AnyObject> = ["ios_bundle_id": bundleID as AnyObject,
                                              "ios_apple_id": APPLE_ID as AnyObject,
                                              "response_type": RESPONSE_TYPE as AnyObject]
                
        
    if NetworkManager.sharedInstance.isConnectedToInternet() {
        NetworkManager.sharedInstance.requestPOSTGETData(urlString: GET_APP_INFO,params:dic,  completion:
            { (resultDictionary, error) -> () in
                if resultDictionary != nil {
                    
                    if API_Switch == "1" {
                        if NetworkManager.sharedInstance.isConnectedToInternet() {
                            GetAppInfo.shared.SaveAppinfo(resultDictionary: resultDictionary!)
                            GetAppInfo.shared.CallParams()
                        }
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1.5) {
                                AdmobManager.shared.Interstitial_AdLoad()
                            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.5) {
                                AdmobManager.shared.loadRewardedAd()
                            }
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+5.0) {
                        AdmobManager.shared.loadRewardedInterstitialAd()
                    }
                }
            })
    } else {
        if API_Switch == "1" {
            GetAppInfo.shared.CallParams()
        }
    }
        
}
    
}
