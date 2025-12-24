//
//  PopupFeedback.swift
//  Music Player
//
//  Created by ajayprasanth on 30/10/24.
//

import UIKit

class PopupFeedback: UIView {

    @IBOutlet weak var GoodBtn:UIButton!
    @IBOutlet weak var NotnowBtn:UIButton!
    
    var sourceVu:PlayerMainViewController!
    
    override func draw(_ rect: CGRect) {
        self.GoodBtn.BorderButton(borderColor: PrimaryColor, ButtonColor: PrimaryColor)
        self.NotnowBtn.BorderButton(borderColor: PrimaryColor, ButtonColor: UIColor.white)
    }

    
    
    @IBAction func GoodBtn_Action(_ sender:UIButton) {
        self.sourceVu.Yes_good_Action()
        self.removeFromSuperview()
    }
    
    @IBAction func Notnow_Action(_ sender:UIButton) {
        self.sourceVu.NeedImprovement_Action()
        self.removeFromSuperview()
    }

    
}
