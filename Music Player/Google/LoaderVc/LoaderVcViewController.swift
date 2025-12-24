//
//  LoaderVcViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 11/09/24.
//

import UIKit

class LoaderVcViewController: UIViewController {

    @IBOutlet var Loader: UIView!
    
    var adtype:String = "Interstitial_AD"
    
    override func viewDidLoad() {
        super.viewDidLoad()

        let imageFrame = CGRect(x: 39, y: 20, width: 50, height: 50)
        
        guard let confettiImageView = UIImageView.fromGif(frame: imageFrame, resourceName: "loader") else { return }
                   self.Loader.addSubview(confettiImageView)
                   confettiImageView.startAnimating()
        
        DispatchQueue.main.asyncAfter(deadline: .now()+3.0, execute: {
            confettiImageView.stopAnimating()
            self.dismiss(animated: true, completion: {
                DispatchQueue.main.asyncAfter(deadline: .now()+0.3, execute: {
                    switch self.adtype {
                    case "Interstitial_AD":
                        AdmobManager.shared.interstitialAddShowApframe(vm: UIApplication.getPresentedViewController()!, Interstitial_AD: true)
                        break
                    case "Reward_Interstitial_AD":
                        AdmobManager.shared.showRI(vm: UIApplication.getPresentedViewController()!, Reward_Interstitial_AD: true)
                        break
                    default:
                        AdmobManager.shared.show(vm: UIApplication.getPresentedViewController()!, RewardAd: "WatchAd")
                        break
                    }
                    
                    
                    
                    
//                    if self.adtype == "Interstitial_AD" {
//                        AdmobManager.shared.interstitialAddShowApframe(vm: UIApplication.getPresentedViewController()!, Interstitial_AD: true)
//                    } else {
//                        AdmobManager.shared.show(vm: UIApplication.getPresentedViewController()!, RewardAd: "WatchAd")
//                    }
                    
                })
            })
        })
        
        
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
}



class loaderProgress:NSObject {
    
    static let shared = loaderProgress()
    
    func callVu(SourceVu:UIViewController, adtype:String = "Interstitial_AD") {
        // Don't show ad loading progress when offline
        guard NetworkManager.sharedInstance.isConnectedToInternet() else {
            return
        }
        
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "LoaderVcViewController") as! LoaderVcViewController
            vc.adtype = adtype
            vc.modalPresentationStyle = .overCurrentContext
            vc.modalTransitionStyle = .crossDissolve
        SourceVu.present(vc, animated: true)
    }
    
}


class TimerClass:NSObject {
    static let shared = TimerClass()
    
    func StartTimer() {
//        900.0
//        var helloWorldTimer = Timer.scheduledTimer(timeInterval: 30.0, target: self, selector: #selector(self.OpenLoader), userInfo: nil, repeats: true)
    }
    
     @objc func OpenLoader() {
         loaderProgress.shared.callVu(SourceVu: (UIApplication.shared.keyWindow?.rootViewController)!)
     }
}



class ClickBasis:NSObject {
    static let shared = ClickBasis()
    
    func Click_Monitor() {
        if UserDefaults.standard.integer(forKey: "ClickCount") <= UserDefaults.standard.integer(forKey: "show_interstitial_row") {
            UserDefaults.standard.setValue(UserDefaults.standard.integer(forKey: "ClickCount")+1, forKey: "ClickCount")
        } else {
            UserDefaults.standard.setValue(0, forKey: "ClickCount")
            loaderProgress.shared.callVu(SourceVu: (UIApplication.shared.keyWindow?.rootViewController)!)
        }
    }
}




class AudioClickBasis:NSObject {
    static let shared = AudioClickBasis()
    
    func Click_Monitor() {
        if UserDefaults.standard.integer(forKey: "AudioClickCount") <= UserDefaults.standard.integer(forKey: "show_interstitial_row") {
            UserDefaults.standard.setValue(UserDefaults.standard.integer(forKey: "AudioClickCount")+1, forKey: "AudioClickCount")
        } else {
            UserDefaults.standard.setValue(0, forKey: "AudioClickCount")
            loaderProgress.shared.callVu(SourceVu: UIApplication.getPresentedViewController()!)
        }
    }
}









extension UIApplication{
class func getPresentedViewController() -> UIViewController? {
    var presentViewController = UIApplication.shared.keyWindow?.rootViewController
    while let pVC = presentViewController?.presentedViewController
    {
        presentViewController = pVC
    }

    return presentViewController
  }
}
