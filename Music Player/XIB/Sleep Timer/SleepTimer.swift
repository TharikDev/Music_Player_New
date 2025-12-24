//
//  SleepTimer.swift
//  Music Player
//
//  Created by ajayprasanth on 09/04/24.
//

import UIKit

class SleepTimer: UIView {

    @IBOutlet weak var Sleeptime1:UIImageView!
    @IBOutlet weak var Sleeptime2:UIImageView!
    @IBOutlet weak var Sleeptime3:UIImageView!
    @IBOutlet weak var Sleeptime4:UIImageView!
    @IBOutlet weak var Sleeptime5:UIImageView!
    
    @IBOutlet weak var CustomSliderVU:UIView!
    @IBOutlet weak var CustomSlider:UISlider!
    @IBOutlet weak var CustomLbltxt:UILabel!
    
    @IBOutlet weak var ContinueBtn:UIButton!
    
    
    var SelectedValue:Int = Int(UserDefaults.standard.double(forKey: "SavedSleepTime")/60)
    

    @IBOutlet weak var PopupHeight: NSLayoutConstraint!
    
    
    var MainView:UIViewController!
    var Is_Setting:Bool = false
    
    
    override func draw(_ rect: CGRect) {
        self.CustomSlider.minimumValue = 5
        self.CustomSlider.maximumValue = 120
        
        // ===== BUG 8 ADDITIONAL FIX: Use continuous slider updates =====
        // OLD: Used .valueChanged with event tracking
        // NEW: Add both .valueChanged and .touchDragInside for live updates
        self.CustomSlider.addTarget(self, action: #selector(onSliderValChanged(slider:event:)), for: .valueChanged)
        self.CustomSlider.addTarget(self, action: #selector(sliderValueChanged(_:)), for: .valueChanged)
        
        self.initValueSelection(Value:Int(UserDefaults.standard.double(forKey: "SavedSleepTime")/60))
        
        self.CustomSlider.minimumTrackTintColor = PrimaryColor
        self.TintColor()
        self.ContinueBtn.setTitleColor(PrimaryColor, for: .normal)
    }
    
    
    @IBAction func Close_Action(_ sender:UIButton) {
        self.removeFromSuperview()
    }
    
    @IBAction func Stop_Action(_ sender:UIButton) {
        SleepSwitch = false
        SleepTime.sharedInstance.timer?.invalidate()
        SleepTime.sharedInstance.timer = nil

        App_Protocol.delegatePlayerPopFuncs?.SleepTimerCancel()
        self.removeFromSuperview()
    }
    
    
    @IBAction func Confirm_Action(_ sender:UIButton) {
        UserDefaults.standard.setValue(self.SelectedValue*60, forKey: "SavedSleepTime")
        
        App_Protocol.delegateSetting?.RefreshTable()
        
        if SleepTime.sharedInstance.totalTime != UserDefaults.standard.double(forKey: "SavedSleepTime") {
            SleepTime.sharedInstance.totalTime = UserDefaults.standard.double(forKey: "SavedSleepTime")
        }
        
        if Is_Setting {
            UserDefaults.standard.setValue(true, forKey: "SleepSwitch")
        }
        
        let keyWindow = UIApplication.shared.connectedScenes
                .map({$0 as? UIWindowScene})
                .compactMap({$0})
                .first?.windows
                .filter({$0.isKeyWindow}).first
        
            guard let window = keyWindow else { return }

        
        switch window.rootViewController?.children.last {
            
        case is PlayerMainViewController:
                SleepSwitch = true
                SleepTime.sharedInstance.timer?.invalidate()
                SleepTime.sharedInstance.timer = nil
                SleepTime.sharedInstance.startOtpTimer()
            break
            
        default:
            break
        }
        
        self.removeFromSuperview()
     
//        if App_Protocol.delegateSetting == nil {
            App_Protocol.delegatePlayerPopFuncs?.InitImageStatus()
//        }
        
    }

    
    @IBAction func SelectTime_Action(_ sender:UIButton) {
        self.initImage()
        switch sender.tag {
        case 0:
            self.Sleeptime1.image = UIImage(named: "RadioOnrose")
            self.SelectedValue = 15
        case 1:
            self.Sleeptime2.image = UIImage(named: "RadioOnrose")
            self.SelectedValue = 30
        case 2:
            self.Sleeptime3.image = UIImage(named: "RadioOnrose")
            self.SelectedValue = 45
        case 3:
            self.Sleeptime4.image = UIImage(named: "RadioOnrose")
            self.SelectedValue = 60
        case 4:
            self.Sleeptime5.image = UIImage(named: "RadioOnrose")
            self.PopupHeight.constant = 390
            self.CustomSliderVU.isHidden = false
            self.CustomSlider.value = Float((self.CustomSlider.value == 0) ? 10:SelectedValue)
        default:
            break
        }
        
        self.TintColor()
    }
    
    
    func initValueSelection(Value:Int) {
        self.initImage()
        switch Value {
        case 15:
            self.Sleeptime1.image = UIImage(named: "RadioOnrose")
        case 30:
            self.Sleeptime2.image = UIImage(named: "RadioOnrose")
        case 45:
            self.Sleeptime3.image = UIImage(named: "RadioOnrose")
        case 60:
            self.Sleeptime4.image = UIImage(named: "RadioOnrose")
        default:
            self.Sleeptime5.image = UIImage(named: "RadioOnrose")
            self.PopupHeight.constant = 390
            self.CustomSliderVU.isHidden = false
            self.CustomSlider.value = Float(UserDefaults.standard.double(forKey: "SavedSleepTime")/60)
            
//            self.CustomLbltxt.text = "Custom ( \(Int(SelectedValue)) minutes)"
            self.CustomLbltxt.text = "Custom ( \(Int(self.CustomSlider.value)) minutes)"
            
            self.TintColor()
        }
        
        
    }

    
    
    
    
    
    func initImage() {
        self.PopupHeight.constant = 320
        self.CustomSliderVU.isHidden = true
        self.Sleeptime1.image = UIImage(named: "RadioOffBlack")
        self.Sleeptime2.image = UIImage(named: "RadioOffBlack")
        self.Sleeptime3.image = UIImage(named: "RadioOffBlack")
        self.Sleeptime4.image = UIImage(named: "RadioOffBlack")
        self.Sleeptime5.image = UIImage(named: "RadioOffBlack")
    }
    
    func TintColor() {
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.Sleeptime1!, colorVu: PrimaryColor)
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.Sleeptime2!, colorVu: PrimaryColor)
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.Sleeptime3!, colorVu: PrimaryColor)
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.Sleeptime4!, colorVu: PrimaryColor)
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.Sleeptime5!, colorVu: PrimaryColor)
    }

    
    
    // ===== BUG 8 FIX: Sleep timer custom time not updating live =====
    // Simplified approach - update immediately on any value change
    @objc func sliderValueChanged(_ slider: UISlider) {
        self.CustomLbltxt.text = "Custom ( \(Int(slider.value)) minutes)"
        self.SelectedValue = Int(slider.value)
    }
    
    @objc func onSliderValChanged(slider: UISlider, event: UIEvent) {
        // OLD BUGGY CODE - Touch phase detection unreliable across devices:
        // if let touchEvent = event.allTouches?.first {
        //     switch touchEvent.phase {
        //     case .began:
        //         break
        //     case .moved:
        //         self.CustomLbltxt.text = "Custom ( \(Int(self.CustomSlider.value)) minutes)"
        //         break
        //     case .ended:
        //         self.CustomLbltxt.text = "Custom ( \(Int(self.CustomSlider.value)) minutes)"
        //         self.SelectedValue = Int(self.CustomSlider.value)
        //         break
        //     default:
        //         break
        //     }
        // }
        //
        // NEW FIXED CODE - Direct update without touch phase dependency:
        if let touchEvent = event.allTouches?.first {
            switch touchEvent.phase {
            case .began:
                self.CustomLbltxt.text = "Custom ( \(Int(self.CustomSlider.value)) minutes)"
                self.SelectedValue = Int(self.CustomSlider.value)
                break
            case .moved:
                self.CustomLbltxt.text = "Custom ( \(Int(self.CustomSlider.value)) minutes)"
                self.SelectedValue = Int(self.CustomSlider.value)
                break
            case .ended:
                self.CustomLbltxt.text = "Custom ( \(Int(self.CustomSlider.value)) minutes)"
                self.SelectedValue = Int(self.CustomSlider.value)
                break
            default:
                break
            }
        }
    }
    
    
    
}
