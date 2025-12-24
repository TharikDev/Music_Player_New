//
//  AdmobManager.swift
//  WhtasWeb
//
//  Created by CATALINA on 11/09/20.
//  Copyright © 2020 MehulKathiriya. All rights reserved.
//

import Foundation
import GoogleMobileAds
import IronSource

 
class AdmobManager : NSObject, GADFullScreenContentDelegate {
   
    static let shared = AdmobManager()
    
    var vc : UIViewController?
    
    private var interstitial: GADInterstitialAd?
    private var rewardedAd: GADRewardedAd?
    private var rewardedInterstitialAd: GADRewardedInterstitialAd?
    
    var testmode:Bool = false
    var GoogleOn:Bool = true
    
    var isPlaying:Bool = false
    
    
    var RewardAd = ""
    var Interstitial_ID = ""
    var Interstitial_AD:Bool = false
    var Reward_Interstitial_AD:Bool = false
    

    
    
    
    func ControllerAcces(window: UIWindow) {
        
    }
    
    
    
    
    
    func ControllerDenied() {
        
    }
    
    
    
    
}
    



extension AdmobManager  {
  
    
    func TimeCalculate() -> Bool {
        if UserDefaults.standard.string(forKey: "GoogleAdTime") ?? "" == "" {
            return true
        }
        else {
            var adtime = UserDefaults.standard.string(forKey: "GoogleAdTime")
            let f = DateFormatter()
            f.dateFormat = "HH:mm"

            if  f.date(from: Date().string(format: "HH:mm"))! >=  f.date(from: adtime!)! {
                return true
            } else {
                return false
            }
        }
    }
    
    
    
    
    func Interstitial_AdLoad() {
        // Don't load ads when offline
        guard NetworkManager.sharedInstance.isConnectedToInternet() else {
            return
        }
        
        let request = GADRequest()
          GADInterstitialAd.load(withAdUnitID:GOOGLE_ADS_INTERSTITIAL_ID,
                                      request: request,
                            completionHandler: { [self] ad, error in
                              if let error = error {
                                  print("error :",error.localizedDescription)
                                return
                              }
                              interstitial = ad
                              interstitial!.fullScreenContentDelegate = self
                            }
          )
    }
    
    
    
    func SplashInterstitial_AdLoad(vm:UIViewController) {
        // Don't load ads when offline
        guard NetworkManager.sharedInstance.isConnectedToInternet() else {
            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.2) {
                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayerMainViewController") as! PlayerMainViewController
                vm.navigationController?.pushViewController(vc, animated: true)
            }
            return
        }
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = [ "6918ed4e6ab40260f554fbd7344a71d0" ]
        
        let request = GADRequest()
          GADInterstitialAd.load(withAdUnitID:GOOGLE_ADS_INTERSTITIAL_ID,
                                      request: request,
                            completionHandler: { [self] ad, error in
                              if let error = error {
                                  DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.2) {
                                      let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayerMainViewController") as! PlayerMainViewController
                                      vm.navigationController?.pushViewController(vc, animated: true)
                                  }
                                return
                              }
                              interstitial = ad
                              interstitial!.fullScreenContentDelegate = self
                         
              self.interstitialAddShowApframe(vm: (UIApplication.shared.keyWindow?.rootViewController)!, Interstitial_AD: true)
              self.vc = vm
                    }
          )
    }
    
    
    
    
  
    func interstitialAddShowApframe(vm:UIViewController, Interstitial_AD:Bool) {
       if interstitial != nil {
           if Player.sharedInstance.player?.timeControlStatus == .playing {
               self.isPlaying = true
               Player.sharedInstance.player?.pause()
           }
           interstitial!.present(fromRootViewController: vm)
        }
        self.Interstitial_AD = Interstitial_AD
    }
    
    

    func adLoader(_ adLoader: GADAdLoader, didFailToReceiveAdWithError error: Error) {
        print("Ad did Fail To Receive Ad.")
    }
        
    
    
    
    
    //////////////////////////////////////////////////////////////////////////////////////////    Reward    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    //////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    
    
    func loadRewardedAd() {
        // Don't load ads when offline
        guard NetworkManager.sharedInstance.isConnectedToInternet() else {
            return
        }
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = [ "6918ed4e6ab40260f554fbd7344a71d0" ]
        
      let request = GADRequest()
        GADRewardedAd.load(withAdUnitID: GOOGLE_ADS_REWARDED, request: request, completionHandler: { [self] ad, error in
        if let error = error {
            print("error :",error.localizedDescription)
          return
        }
        rewardedAd = ad
        rewardedAd?.fullScreenContentDelegate = self
      }
      )
        
    }
    
    
    
    /// Tells the delegate that the ad failed to present full screen content.
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        let dispatchAfter = DispatchTimeInterval.seconds(ads_duration*60)
        
        if self.Interstitial_AD {
            self.Interstitial_AdLoad()
        } else if self.Reward_Interstitial_AD {
            DispatchQueue.main.asyncAfter(deadline: .now()+dispatchAfter, execute: {
                self.loadRewardedInterstitialAd()
            })
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now()+dispatchAfter, execute: {
                self.loadRewardedAd()
            })
        }
        // ===== BUG 14 FIX (Part 1): Speed resets to default after ad =====
        // OLD BUGGY CODE - Just called play() which resets rate to 1.0:
        // if self.isPlaying {
        //     self.isPlaying = false
        //     Player.sharedInstance.player?.play()
        // }
        //
        // NEW FIXED CODE - Restore user's selected speed after ad:
        if self.isPlaying {
            self.isPlaying = false
            Player.sharedInstance.player?.play()
            if let value:Float = Float(SpeedSelected.replacingOccurrences(of: "x", with: "")) {
                Player.sharedInstance.player?.rate = value
            }
        }
    }

    /// Tells the delegate that the ad will present full screen content.
    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
      print("Ad will present full screen content.")
    }

    /// Tells the delegate that the ad dismissed full screen content.
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        

        let dispatchAfter = DispatchTimeInterval.seconds(ads_duration*60)
        
        if self.Interstitial_AD {
            self.Interstitial_AdLoad()
        } else if self.Reward_Interstitial_AD {
            DispatchQueue.main.asyncAfter(deadline: .now()+dispatchAfter, execute: {
                self.loadRewardedInterstitialAd()
            })
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now()+dispatchAfter, execute: {
                self.loadRewardedAd()
            })
        }
        
        // ===== BUG 14 FIX (Part 2): Speed resets to default after ad =====
        // OLD BUGGY CODE - Just called play() which resets rate to 1.0:
        // if self.isPlaying {
        //     self.isPlaying = false
        //     Player.sharedInstance.player?.play()
        // }
        //
        // NEW FIXED CODE - Restore user's selected speed after ad:
        if self.isPlaying {
            self.isPlaying = false
            Player.sharedInstance.player?.play()
            if let value:Float = Float(SpeedSelected.replacingOccurrences(of: "x", with: "")) {
                Player.sharedInstance.player?.rate = value
            }
        }
    }
    
    
    
    func rewardedAd(_ rewardedAd: GADRewardedAd, userDidEarn reward: GADAdReward) {
       print("Reward Claimed")
    }
    
    
      
    func show(vm:UIViewController, RewardAd:String) {
        self.RewardAd = RewardAd
          
        if let ad = rewardedAd {
          ad.present(fromRootViewController: vm) {
            let reward = ad.adReward
          }
        } else {
            
        }
      }
    
    
    func loadRewardedInterstitialAd() {
        // Don't load ads when offline
        guard NetworkManager.sharedInstance.isConnectedToInternet() else {
            return
        }
        
            GADRewardedInterstitialAd.load(withAdUnitID: GOOGLE_REWARD_INTERSTITIAL_ID,
                                           request: GADRequest()) { ad, error in
                if let error = error {
                    print("Failed to load ad: \(error.localizedDescription)")
                    return
                }
                self.rewardedInterstitialAd = ad
                self.rewardedInterstitialAd?.fullScreenContentDelegate = self
            }
        }
    
    
    func showRI(vm:UIViewController, Reward_Interstitial_AD:Bool) {
        if let ad = rewardedInterstitialAd {
               ad.present(fromRootViewController: vm) {
                   let reward = ad.adReward
               }
           } else {
               print("Ad wasn't ready")
           }
        
        self.Reward_Interstitial_AD = Reward_Interstitial_AD
        
    }
    
             
}





//  MARK: Interstitial Ad

extension  AdmobManager {
    
    
    
    func interstitialDidLoad() {
        print("interstitial Did Load ")
    }
    
    func interstitialDidFailToLoadWithError(_ error: Error!) {
        print("interstitial Did Fail To Load With Error")
    }
        
    func interstitialDidOpen() {
        print("interstitial Did Open")
    }
    
    func interstitialDidClose() {
        
    }
    
    func interstitialDidShow() {
        print("interstitial Did Show")
    }
    
    func interstitialDidFailToShowWithError(_ error: Error!) {
    }
    
    func didClickInterstitial() {
        print("did Click Interstitial")
    }
    
    func initializationDidComplete() {
        print("initialization Did Complete")
    }
        
    
    
}



/// =>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>
/// =>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>

extension AdmobManager: ISInitializationDelegate, LevelPlayInterstitialDelegate, LevelPlayRewardedVideoDelegate  {
 
    

    
    func IronSource_Interstitial_AdLoad() {
        // Don't load ads when offline
        guard NetworkManager.sharedInstance.isConnectedToInternet() else {
            return
        }
        
        IronSource.setLevelPlayInterstitialDelegate(self)
        IronSource.initWithAppKey(IRONSOURCE_KEY, delegate: self)
        IronSource.initWithAppKey(IRONSOURCE_KEY, adUnits:[IS_INTERSTITIAL])
        DispatchQueue.main.async {
            IronSource.loadInterstitial()
        }
    }
    
    
    
    func IronSource_Reward_AdLoad() {
        // Don't load ads when offline
        guard NetworkManager.sharedInstance.isConnectedToInternet() else {
            return
        }
        
        IronSource.setLevelPlayRewardedVideoDelegate(self)
        IronSource.initWithAppKey(IRONSOURCE_KEY, delegate: self)
        IronSource.initWithAppKey(IRONSOURCE_KEY, adUnits:[IS_INTERSTITIAL])
        DispatchQueue.main.async {
            IronSource.loadRewardedVideo()
        }
    }
    
    
    
    
    
    func IronSource_Interstitial_ShowAds(vw : UIViewController) {
        vc = vw
        if IronSource.hasInterstitial() {
            DispatchQueue.main.async {
                IronSource.showInterstitial(with: vw)
            }
        }
    }
    
    
    

    func IronSource_Reward_ShowAds(vw : UIViewController, RewardAd:String) {
        
        self.RewardAd = RewardAd
        if IronSource.hasInterstitial() {
            DispatchQueue.main.async {
                IronSource.showRewardedVideo(with: vw)
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.5) {
                self.ControllerDenied()
            }
        }
    }
    
        
        
}





//  MARK: Interstitial Ad

extension  AdmobManager {
     
    func didLoad(with adInfo: ISAdInfo!) {
        print("did Load")
    }
    
    func didFailToLoadWithError(_ error: Error!) {
        self.IronSource_Interstitial_AdLoad()
    }
    
    func didOpen(with adInfo: ISAdInfo!) {
        print("did Open")
    }
    
    func didShow(with adInfo: ISAdInfo!) {
        print("did Show")
    }
    
    func didFailToShowWithError(_ error: Error!, andAdInfo adInfo: ISAdInfo!) {
        self.IronSource_Interstitial_AdLoad()
    }
    
    func didClick(with adInfo: ISAdInfo!) {
        print("did Click")
    }
    
    func didClose(with adInfo: ISAdInfo!) {
        self.IronSource_Interstitial_AdLoad()
    }
    
    
    
    
    //////////////////////////////////////////////////////////////////////////////////////////   Iron Source  reward Ads    ////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    func rewardedVideoHasChangedAvailability(_ available: Bool) {
        
    }
 
    
    func rewardedVideoDidFailToShowWithError(_ error: Error!) {
        self.ControllerDenied()
        DispatchQueue.main.async {
            (UIApplication.shared.keyWindow?.rootViewController)!.view.makeToast("Ad not Available", duration: 2.0, position: .bottom)
        }
    }
    
    func rewardedVideoDidOpen() {
        
    }
    
    func rewardedVideoDidClose() {
        
        let keyWindow = UIApplication.shared.connectedScenes
                .map({$0 as? UIWindowScene})
                .compactMap({$0})
                .first?.windows
                .filter({$0.isKeyWindow}).first
        
            guard let window = keyWindow else { return }
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()) {
            self.ControllerAcces(window: window)
            
        }
        
        self.IronSource_Reward_AdLoad()
    }
    
    
    
    func didReceiveReward(forPlacement placementInfo: ISPlacementInfo!, with adInfo: ISAdInfo!) {
        if RewardAd == "OpenCard" {
            UserDefaults.standard.setValue(Date().string(format: "MM/dd/yy HH:mm:ss"), forKey: "CardAdTime")
        }
    }
    
    func didClick(_ placementInfo: ISPlacementInfo!, with adInfo: ISAdInfo!) {
        print("did Click ")
    }
    
    
    func hasAvailableAd(with adInfo: ISAdInfo!) {
        print("has Available Ad")
    }
    
    func hasNoAvailableAd() {
        print("has No Available Ad")
    }

    
    
}



/// =>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>
/// =>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>




