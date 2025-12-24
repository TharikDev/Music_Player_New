//
//  SleeptimerAlert.swift
//  Music Player
//
//  Created by ajayprasanth on 10/04/24.
//

import UIKit

class SleeptimerAlert: UIView, SleepProtocol {
    

    @IBOutlet weak var AlertTxt:UILabel!
    @IBOutlet weak var OKBtn:UIButton!
    
    
    
    override func draw(_ rect: CGRect) {
        App_Protocol.delegateSleepProtocol = self
        self.AlertTxt.text = "Application will close at \n\n60 seconds"
        self.OKBtn.titleLabel?.textColor = PrimaryColor
    }
    
    
    func AlertTimeRefresh(Time:Int) {
        self.AlertTxt.text = "Application will close at \n\n\(Time) seconds"
        if Time <= 1 {
            self.removeFromSuperview()
        }
    }

    
    @IBAction func StopTimer(_ sender:UIButton) {
        SleepTime.sharedInstance.stopTimer()
        self.removeFromSuperview()
    }
    
    
    @IBAction func Okey(_ sender:UIButton) {
        self.removeFromSuperview()
    }
    
    
}



