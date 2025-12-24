//
//  Speed.swift
//  Music Player
//
//  Created by ajayprasanth on 09/04/24.
//

import UIKit

class Speed: UIView {

    var MainView:UIViewController!
    
    @IBOutlet weak var SpeedVu1:UIView!
    @IBOutlet weak var SpeedVu2:UIView!
    @IBOutlet weak var SpeedVu3:UIView!
    @IBOutlet weak var SpeedVu4:UIView!
    @IBOutlet weak var SpeedVu5:UIView!
    @IBOutlet weak var SpeedVu6:UIView!
    @IBOutlet weak var SpeedVu7:UIView!
    @IBOutlet weak var SpeedVu8:UIView!
    
    
    @IBOutlet weak var SpeedLbl1:UILabel!
    @IBOutlet weak var SpeedLbl2:UILabel!
    @IBOutlet weak var SpeedLbl3:UILabel!
    @IBOutlet weak var SpeedLbl4:UILabel!
    @IBOutlet weak var SpeedLbl5:UILabel!
    @IBOutlet weak var SpeedLbl6:UILabel!
    @IBOutlet weak var SpeedLbl7:UILabel!
    @IBOutlet weak var SpeedLbl8:UILabel!
    
    @IBOutlet weak var CurrentSpeedLbl:UILabel!
    @IBOutlet weak var SpeedSlider:UISlider!
    @IBOutlet weak var DoneBtn:UIButton!
    
    
    var selectSpeed:String = SpeedSelected
    
    override func draw(_ rect: CGRect) {
        self.SpeedSlider.minimumValue = 0.25
        self.SpeedSlider.maximumValue = 2.00
        self.SpeedSlider.value = 1.00
        
        self.SpeedSlider.addTarget(self, action: #selector(onSliderValChanged(slider:event:)), for: .valueChanged)
        self.CheckValue()
        
        SpeedSlider.minimumTrackTintColor = PrimaryColor
        DoneBtn.titleLabel?.textColor = PrimaryColor
        
    }
    

    @IBAction func SpeedTime_Action(_ sender:UIButton) {
        self.ResetView()
        
        switch sender.tag {
        case 0:
            self.SpeedVu1.backgroundColor = PrimaryColor
            self.SpeedLbl1.textColor = UIColor.white
            self.selectSpeed = "0.25x"
        case 1:
            self.SpeedVu2.backgroundColor = PrimaryColor
            self.SpeedLbl2.textColor = UIColor.white
            self.selectSpeed = "0.50x"
        case 2:
            self.SpeedVu3.backgroundColor = PrimaryColor
            self.SpeedLbl3.textColor = UIColor.white
            self.selectSpeed = "0.75x"
        case 3:
            self.SpeedVu4.backgroundColor = PrimaryColor
            self.SpeedLbl4.textColor = UIColor.white
            self.selectSpeed = "1.00x"
        case 4:
            self.SpeedVu5.backgroundColor = PrimaryColor
            self.SpeedLbl5.textColor = UIColor.white
            self.selectSpeed = "1.25x"
        case 5:
            self.SpeedVu6.backgroundColor = PrimaryColor
            self.SpeedLbl6.textColor = UIColor.white
            self.selectSpeed = "1.50x"
        case 6:
            self.SpeedVu7.backgroundColor = PrimaryColor
            self.SpeedLbl7.textColor = UIColor.white
            self.selectSpeed = "1.75x"
        case 7:
            self.SpeedVu8.backgroundColor = PrimaryColor
            self.SpeedLbl8.textColor = UIColor.white
            self.selectSpeed = "2.00x"
        default:
            break
        }


        if let value:Float = Float(self.selectSpeed.replacingOccurrences(of: "x", with: "")) {
            self.SpeedSlider.value = value
            if Player.sharedInstance.player?.timeControlStatus == .playing {
                Player.sharedInstance.player?.rate = value
            } else {
                Player.sharedInstance.player?.rate = value
                Player.sharedInstance.player?.pause()
            }
        }
        
        self.CurrentSpeedLbl.text = self.selectSpeed
    }
    
    
    @objc func onSliderValChanged(slider: UISlider, event: UIEvent) {
        if let touchEvent = event.allTouches?.first {
            switch touchEvent.phase {
            case .began:
                break
            case .moved:
                self.CurrentSpeedLbl.text = String(format: "%0.2fx",self.SpeedSlider.value)
                break
            case .ended:
                self.CurrentSpeedLbl.text = String(format: "%0.2fx",self.SpeedSlider.value)
                if let value:Float = Float(self.selectSpeed.replacingOccurrences(of: "x", with: "")) {
                    self.SpeedSlider.value = value
                    if Player.sharedInstance.player?.timeControlStatus == .playing {
                        Player.sharedInstance.player?.rate = self.SpeedSlider.value
                    } else {
                        Player.sharedInstance.player?.rate = self.SpeedSlider.value
                        Player.sharedInstance.player?.pause()
                    }
                }
                break
            default:
                break
            }

            self.ResetView()
            SpeedSelected = self.CurrentSpeedLbl.text!
            DispatchQueue.main.async {
                self.CheckValue()
            }
        }
    }
    
    
    
    
    
    func CheckValue() {
        
        
        switch SpeedSelected {
        case "0.25x":
            self.SpeedVu1.backgroundColor = PrimaryColor
            self.SpeedLbl1.textColor = UIColor.white
        case "0.50x":
            self.SpeedVu2.backgroundColor = PrimaryColor
            self.SpeedLbl2.textColor = UIColor.white
        case "0.75x":
            self.SpeedVu3.backgroundColor = PrimaryColor
            self.SpeedLbl3.textColor = UIColor.white
        case "1.00x":
            self.SpeedVu4.backgroundColor = PrimaryColor
            self.SpeedLbl4.textColor = UIColor.white
        case "1.25x":
            self.SpeedVu5.backgroundColor = PrimaryColor
            self.SpeedLbl5.textColor = UIColor.white
        case "1.50x":
            self.SpeedVu6.backgroundColor = PrimaryColor
            self.SpeedLbl6.textColor = UIColor.white
        case "1.75x":
            self.SpeedVu7.backgroundColor = PrimaryColor
            self.SpeedLbl7.textColor = UIColor.white
        case "2.00x":
            self.SpeedVu8.backgroundColor = PrimaryColor
            self.SpeedLbl8.textColor = UIColor.white
        default:
            break
        }
        
        
        if let Slidervalue = Float(SpeedSelected.replacingOccurrences(of: "x", with: "")) {
            self.SpeedSlider.value = Slidervalue
        }
        self.CurrentSpeedLbl.text = SpeedSelected
        
    }
    
    
    
    func ResetView() {
        self.SpeedVu1.backgroundColor = GrayColor
        self.SpeedVu2.backgroundColor = GrayColor
        self.SpeedVu3.backgroundColor = GrayColor
        self.SpeedVu4.backgroundColor = GrayColor
        self.SpeedVu5.backgroundColor = GrayColor
        self.SpeedVu6.backgroundColor = GrayColor
        self.SpeedVu7.backgroundColor = GrayColor
        self.SpeedVu8.backgroundColor = GrayColor
        
        self.SpeedLbl1.textColor = UIColor.black
        self.SpeedLbl2.textColor = UIColor.black
        self.SpeedLbl3.textColor = UIColor.black
        self.SpeedLbl4.textColor = UIColor.black
        self.SpeedLbl5.textColor = UIColor.black
        self.SpeedLbl6.textColor = UIColor.black
        self.SpeedLbl7.textColor = UIColor.black
        self.SpeedLbl8.textColor = UIColor.black
        
    }
    
    
    
    
    @IBAction func Confirm_Action(_ sender:UIButton) {
        SpeedSelected = self.selectSpeed
        App_Protocol.delegatePlayerPopFuncs?.InitISpeedStatus()
        self.removeFromSuperview()  
    }
    
    
}
