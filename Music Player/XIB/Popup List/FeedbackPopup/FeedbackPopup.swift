//
//  FeedbackPopup.swift
//  Music Player
//
//  Created by ajayprasanth on 30/10/24.
//

import UIKit

class FeedbackPopup: UIView {

    @IBOutlet weak var FeedbackBtn:UIButton!
    @IBOutlet weak var NotnowBtn:UIButton!
    
    var sourceVu:PlayerMainViewController!

    override func draw(_ rect: CGRect) {
        self.FeedbackBtn.BorderButton(borderColor: PrimaryColor, ButtonColor: PrimaryColor)
        self.NotnowBtn.BorderButton(borderColor: PrimaryColor, ButtonColor: UIColor.white)
    }


    @IBAction func FeedbackBtn_Action(_ sender: Any) {
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "FeedbackViewController") as! FeedbackViewController
            self.sourceVu.navigationController?.pushViewController(vc, animated: true)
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
    
    
}
