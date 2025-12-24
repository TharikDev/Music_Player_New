//
//  GoogleBannerAD.swift
//  NKJV Bible
//
//  Created by ajayprasanth on 31/05/23.
//

import UIKit
import GoogleMobileAds

class GoogleBannerAD: NSObject, GADFullScreenContentDelegate,  GADBannerViewDelegate {
    
    static let shared = GoogleBannerAD()
    var SourceVC:UIViewController?
    var adBannerView: GADBannerView!
    
    func loadAd () {
        // Don't load ads when offline
        guard NetworkManager.sharedInstance.isConnectedToInternet() else {
            return
        }
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = [ "6918ed4e6ab40260f554fbd7344a71d0" ]
        
        self.adBannerView.load(GADRequest())
    }
    
    func InitBanner(width:CGFloat ,height:CGFloat) -> GADBannerView {
        self.adBannerView = GADBannerView(adSize: GADAdSizeFromCGSize(CGSize(width: width, height: height)))
        self.adBannerView.adUnitID = GOOGLE_BANNER_ADS
        self.adBannerView.delegate = self
        self.adBannerView.backgroundColor = .clear
        self.adBannerView.rootViewController = SourceVC
        self.adBannerView.sizeToFit()
        return self.adBannerView
    }
    
    
    private func bannerView(banner: GADBannerView!, didFailToReceiveAdWithError error: NSError!) {
        print("didFailToReceiveAdWithError: \(error.localizedDescription)")
    }
    
    
}
