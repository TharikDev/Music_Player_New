//
//  SplashViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 02/11/23.
//

import UIKit
//import Photos
import MediaPlayer
import AppTrackingTransparency
import SwiftUI

class SplashViewController: UIViewController {

    
    private func checkPermissionForMusic() -> Bool {
        switch MPMediaLibrary.authorizationStatus() {
        case .authorized:
            return true
        default:
            return false
        }
    }
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let imageFrame = CGRect(x: Int(ScreenWidth/2)-25, y: Int(ScreenHeight-125), width: 50, height: 50)
        
        guard let confettiImageView = UIImageView.fromGif(frame: imageFrame, resourceName: "loader") else { return }
                   self.view.addSubview(confettiImageView)
                   confettiImageView.startAnimating()
        
        // STEP 1: Load product IDs first (API > Cache > Local)
        // This must happen BEFORE fetching products
        loadProductIDsAndPrices()
        
        // STEP 2: Load API data
        DispatchQueue.main.async {
            BookApi.shared.GetBookCatagory()
        }
    }
    
    // MARK: - Load Product IDs and Prices (Priority: API > Cache > Local)
    private func loadProductIDsAndPrices() {
        print("📱 [Splash] Starting product loading...")
        
        // STEP 1: Load product IDs with fallback (API > Cache > Local)
        GetAppInfo.shared.CallParams()
        print("   ✅ Product IDs loaded: Yearly=\(SUBSCRIPTIONID_OneYear), Monthly=\(SUBSCRIPTIONID_One_month)")
        
        // STEP 2: Fetch products and prices from App Store
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            if IS_SUBSCRIPTION_ENABLE == 1 {
                // Fetch products in background - prices will be cached in UserDefaults
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    StoreManager.shared.fetchProducts()
                    print("   🔄 Fetching products from App Store...")
                }
            }
        } else {
            // No internet - use cached prices from previous session
            print("   ⚠️ No internet - using cached prices (PriceTag1, PriceTag2, PriceTag3)")
        }
    }
    
    
    
    override func viewWillAppear(_ animated: Bool) {
    
        AllSongInfo.removeAll()
        CurrentPlaylist.removeAll()
        UnShuffeldPlaylist.removeAll()

        ALLFOLDERNAME.removeAll()
        ALLFOLDER.removeAll()        
        ALLFILES.removeAll()
        
        // Request ATT BEFORE onboarding (standard practice - like other apps)
        if !UserDefaults.standard.bool(forKey: "AppTrackEnable") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
                ATTrackingManager.requestTrackingAuthorization(completionHandler: { status in
                    if status == .authorized {
                        print("App tracking approved")
                    } else {
                        print("App tracking denied")
                    }
                    UserDefaults.standard.setValue(true, forKey: "AppTrackEnable")
                    
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 0.2) {
                        if UserDefaults.standard.string(forKey: "AppOpenFirst") ?? "0" == "0" {
                            self.presentOnboardingView()
                        } else {
                            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayerMainViewController") as! PlayerMainViewController
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                })
            })
        } else {
            
            let status = MPMediaLibrary.authorizationStatus()
            if status.rawValue != 0 {
                MediaUpdateSongs.Shared.fetchAllMusic(completion: {_,_ in
                    GetAllmp3CutSongs.GetAll()
                    let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayerMainViewController") as! PlayerMainViewController
                    self.navigationController?.pushViewController(vc, animated: true)
                })
            } else {
                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayerMainViewController") as! PlayerMainViewController
                self.navigationController?.pushViewController(vc, animated: true)
            }
        
        }
    }
    
    // MARK: - Present SwiftUI Onboarding (Start with Questions)
     private func presentOnboardingView() {
         // Start with OptionsContentView - it handles its own navigation
         let optionsView = OptionsContentView()
         let hostingController = UIHostingController(rootView: optionsView)
         hostingController.modalPresentationStyle = .fullScreen
         hostingController.modalTransitionStyle = .crossDissolve
         
         // Push instead of present to maintain navigation stack
         self.navigationController?.pushViewController(hostingController, animated: true)
     }
    
    
}

extension UIImageView {
    static func fromGif(frame: CGRect, resourceName: String) -> UIImageView? {
        guard let path = Bundle.main.path(forResource: resourceName, ofType: "gif") else {
            print("Gif does not exist at that path")
            return nil
        }
        let url = URL(fileURLWithPath: path)
        guard let gifData = try? Data(contentsOf: url),
            let source =  CGImageSourceCreateWithData(gifData as CFData, nil) else { return nil }
        var images = [UIImage]()
        let imageCount = CGImageSourceGetCount(source)
        for i in 0 ..< imageCount {
            if let image = CGImageSourceCreateImageAtIndex(source, i, nil) {
                images.append(UIImage(cgImage: image))
            }
        }
        let gifImageView = UIImageView(frame: frame)
        gifImageView.animationImages = images
        return gifImageView
    }
}
