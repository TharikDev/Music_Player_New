//
//  NativeAd.swift
//  Smart Bible
//
//  Created by ajayprasanth on 23/11/23.
//


import UIKit
import GoogleMobileAds



class TestAdView: UIView, GADVideoControllerDelegate {
    
    
    var nativeAdView: GADNativeAdView!
    var adLoader: GADAdLoader!
    let adUnitID = GOOGLE_NATIVE_AD_ID
    var SourceVc: UIViewController!
    
    
    override func draw(_ rect: CGRect) {
        // Don't load ads when offline
        guard NetworkManager.sharedInstance.isConnectedToInternet() else {
            return
        }
        
        guard
          let nibObjects = Bundle.main.loadNibNamed("NativeAdView", owner: nil, options: nil),
          let adView = nibObjects.first as? GADNativeAdView
        else {
          return
        }
        
        nativeAdView = adView
        self.addSubview(nativeAdView)
        nativeAdView.translatesAutoresizingMaskIntoConstraints = false
        let viewDictionary = ["_nativeAdView": nativeAdView!]
        
        
        self.addConstraints(
          NSLayoutConstraint.constraints(
            withVisualFormat: "H:|[_nativeAdView]|",
            options: NSLayoutConstraint.FormatOptions(rawValue: 0), metrics: nil, views: viewDictionary)
        )
        
        self.addConstraints(
          NSLayoutConstraint.constraints(
            withVisualFormat: "V:|[_nativeAdView]|",
            options: NSLayoutConstraint.FormatOptions(rawValue: 0), metrics: nil, views: viewDictionary)
        )
        
        
        adLoader = GADAdLoader(
          adUnitID: adUnitID, rootViewController: SourceVc,
          adTypes: [.native], options: nil)
        adLoader.delegate = self
        adLoader.load(GADRequest())
        
        
    }
    
    
    
    func imageOfStars(from starRating: NSDecimalNumber?) -> UIImage? {
      guard let rating = starRating?.doubleValue else {
        return nil
      }
      if rating >= 5 {
        return UIImage(named: "stars_5")
      } else if rating >= 4.5 {
        return UIImage(named: "stars_4_5")
      } else if rating >= 4 {
        return UIImage(named: "stars_4")
      } else if rating >= 3.5 {
        return UIImage(named: "stars_3_5")
      } else {
        return nil
      }
    }
    
    
    
}




extension TestAdView: GADNativeAdLoaderDelegate {
    
    
    func adLoader(_ adLoader: GADAdLoader, didFailToReceiveAdWithError error: Error) {
        
    }
    

  func adLoader(_ adLoader: GADAdLoader, didReceive nativeAd: GADNativeAd) {

    
    nativeAd.delegate = self

    (nativeAdView.headlineView as? UILabel)?.text = nativeAd.headline
    nativeAdView.mediaView?.mediaContent = nativeAd.mediaContent

    let mediaContent = nativeAd.mediaContent
    if mediaContent.hasVideoContent {

      mediaContent.videoController.delegate = self
    }

    

    (nativeAdView.bodyView as? UILabel)?.text = nativeAd.body
    nativeAdView.bodyView?.isHidden = nativeAd.body == nil

    (nativeAdView.callToActionView as? UIButton)?.setTitle(nativeAd.callToAction, for: .normal)
    nativeAdView.callToActionView?.isHidden = nativeAd.callToAction == nil

    (nativeAdView.iconView as? UIImageView)?.image = nativeAd.icon?.image
    nativeAdView.iconView?.isHidden = nativeAd.icon == nil

    (nativeAdView.starRatingView as? UIImageView)?.image = imageOfStars(from: nativeAd.starRating)
    nativeAdView.starRatingView?.isHidden = nativeAd.starRating == nil

      
    (nativeAdView.advertiserView as? UILabel)?.text = nativeAd.advertiser
    nativeAdView.advertiserView?.isHidden = nativeAd.advertiser == nil


//    nativeAdView.callToActionView?.isUserInteractionEnabled = false
//    nativeAdView.nativeAd = nativeAd

  }
}






// MARK: - GADNativeAdDelegate implementation
extension TestAdView: GADNativeAdDelegate {

  func nativeAdDidRecordClick(_ nativeAd: GADNativeAd) {
    print("\(#function) called")
  }

  func nativeAdDidRecordImpression(_ nativeAd: GADNativeAd) {
    print("\(#function) called")
  }

  func nativeAdWillPresentScreen(_ nativeAd: GADNativeAd) {
    print("\(#function) called")
  }

  func nativeAdWillDismissScreen(_ nativeAd: GADNativeAd) {
    print("\(#function) called")
  }

  func nativeAdDidDismissScreen(_ nativeAd: GADNativeAd) {
    print("\(#function) called")
  }

  func nativeAdWillLeaveApplication(_ nativeAd: GADNativeAd) {
    print("\(#function) called")
  }
}
