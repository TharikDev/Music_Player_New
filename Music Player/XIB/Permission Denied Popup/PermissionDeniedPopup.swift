//
//  PermissionDeniedPopup.swift
//  Music Player
//
//  Created by ajayprasanth on 20/04/24.
//

import UIKit

class PermissionDeniedPopup: UIView {

    @IBOutlet weak var PopupView: UIVisualEffectView!
    var MainView:UIViewController!
    
    
    override func draw(_ rect: CGRect) {
        self.PopupView.layer.cornerRadius = 10
        self.PopupView.layer.masksToBounds = true
    }
    
    
    @IBAction func Setting_Action(_ sender: Any) {
        SettingNavigate.sharedInstance.settingsNavigate()
        self.removeFromSuperview()
    }
    
    @IBAction func NotNow_Action(_ sender: Any) {
        self.removeFromSuperview()
    }
 
    

}
