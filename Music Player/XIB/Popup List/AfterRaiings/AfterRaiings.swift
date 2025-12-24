//
//  AfterRaiings.swift
//  Music Player
//
//  Created by ajayprasanth on 30/10/24.
//

import UIKit
import StoreKit


class AfterRaiings: UIView {

    @IBOutlet weak var RateBtn1: UIButton!
    @IBOutlet weak var RateBtn2: UIButton!
    @IBOutlet weak var RateBtn3: UIButton!
    @IBOutlet weak var RateBtn4: UIButton!
    @IBOutlet weak var RateBtn5: UIButton!
    
    
    @IBOutlet weak var RateBtn:UIButton!
    @IBOutlet weak var NotnowBtn:UIButton!
    
    var sourceVu:PlayerMainViewController!
    var RateStarCount:Int = 0

    override func draw(_ rect: CGRect) {
        self.RateBtn.BorderButton(borderColor: PrimaryColor, ButtonColor: PrimaryColor)
        self.NotnowBtn.BorderButton(borderColor: PrimaryColor, ButtonColor: UIColor.white)
        
        self.RateBtn1.setImage(UIImage(named: "GrayStar"), for: .normal)
        self.RateBtn2.setImage(UIImage(named: "GrayStar"), for: .normal)
        self.RateBtn3.setImage(UIImage(named: "GrayStar"), for: .normal)
        self.RateBtn4.setImage(UIImage(named: "GrayStar"), for: .normal)
        self.RateBtn5.setImage(UIImage(named: "GrayStar"), for: .normal)
    }
    
    
    
    
    @IBAction func RateHere_Action(_ sender: Any) {
        if NetworkManager.sharedInstance.isConnectedToInternet() {
              SKStoreReviewController.requestReviewInCurrentScene()
            self.removeFromSuperview()
        } else {
            DispatchQueue.main.async {
                self.sourceVu.view.makeToast("No internet connection", duration: 2.0, position: .center)
            }
        }
    }
    
    
    @IBAction func Notnow_Action(_ sender: Any) {
        self.removeFromSuperview()
    }
        
    
    
    @IBAction func StarRating(_ sender: Any) {
//        guard let button = sender as? UIButton else {
//            return
//        }
//        
//        self.RateBtn1.setImage(UIImage(named: (button.tag >= 1 ? "star-1":"GrayStar")), for: .normal)
//        self.RateBtn2.setImage(UIImage(named: (button.tag >= 2 ? "star-1":"GrayStar")), for: .normal)
//        self.RateBtn3.setImage(UIImage(named: (button.tag >= 3 ? "star-1":"GrayStar")), for: .normal)
//        self.RateBtn4.setImage(UIImage(named: (button.tag >= 4 ? "star-1":"GrayStar")), for: .normal)
//        self.RateBtn5.setImage(UIImage(named: (button.tag >= 5 ? "star-1":"GrayStar")), for: .normal)
//
//        
//        self.RateBtn.backgroundColor =  PrimaryColor
//        self.RateStarCount = button.tag
//        
//        
//        if button.tag <= 3 {
//            UserDefaults.standard.setValue(Date.Week.string(format: "dd-MM-yyyy"), forKey: "RateAction")
//        } else {
//            UserDefaults.standard.setValue("RateNotShared", forKey: "Rate5")
//        }
        
    }
    

    
    
    
    

}
