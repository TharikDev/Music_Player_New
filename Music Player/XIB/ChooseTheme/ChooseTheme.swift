//
//  ChooseTheme.swift
//  Music Player
//
//  Created by ajayprasanth on 10/04/24.
//

import UIKit

class ChooseTheme: UIView {

    @IBOutlet weak var ContinueBtn: UIButton!
    
    @IBOutlet weak var Color1Vu: UIView!
    @IBOutlet weak var Color2Vu: UIView!
    @IBOutlet weak var Color3Vu: UIView!
    @IBOutlet weak var Color4Vu: UIView!
    
    
    @IBOutlet weak var Tick1Vu: UIImageView!
    @IBOutlet weak var Tick2Vu: UIImageView!
    @IBOutlet weak var Tick3Vu: UIImageView!
    @IBOutlet weak var Tick4Vu: UIImageView!
    
    var MainView:SettingsViewController?

    override func draw(_ rect: CGRect) {
        self.ContinueBtn.borderStyle(Color: UIColor.black, radius: 10)
        
        self.CheckSelection(SelectedColor: UserDefaults.standard.color(forKey: "PrimaryColor") ?? PrimaryColor)
    }
    
    func CheckSelection(SelectedColor:UIColor) {
        self.initTick()
        switch SelectedColor {
        case HexColorConvert.shared.hexStringToUIColor(hex: "DC3871"):
            self.Tick1Vu.isHidden = false
        case HexColorConvert.shared.hexStringToUIColor(hex: "DC9038"):
            self.Tick2Vu.isHidden = false
        case HexColorConvert.shared.hexStringToUIColor(hex: "24BC57"):
            self.Tick3Vu.isHidden = false
        case HexColorConvert.shared.hexStringToUIColor(hex: "0079AD"):
            self.Tick4Vu.isHidden = false
        default:
            break
        }
    }
    
    
    
    @IBAction func SelectColor_Action(_ sender:UIButton) {
        self.initTick()
        
        switch sender.tag {
        case 0:
            self.Tick1Vu.isHidden = false
        case 1:
            self.Tick2Vu.isHidden = false
        case 2:
            self.Tick3Vu.isHidden = false
        case 3:
            self.Tick4Vu.isHidden = false
        default:
            break
        }
        
    }
    
    
    func initTick() {
        self.Tick1Vu.isHidden = true
        self.Tick2Vu.isHidden = true
        self.Tick3Vu.isHidden = true
        self.Tick4Vu.isHidden = true
    }
    

    
    @IBAction func Continue_Action(_ sender:UIButton) {
        
        sender.isEnabled = false
        
        if !self.Tick1Vu.isHidden {
            UserDefaults.standard.set(Color1Vu.backgroundColor, forKey: "PrimaryColor")
        } else if !self.Tick2Vu.isHidden {
            UserDefaults.standard.set(Color2Vu.backgroundColor, forKey: "PrimaryColor")
        } else if !self.Tick3Vu.isHidden {
            UserDefaults.standard.set(Color3Vu.backgroundColor, forKey: "PrimaryColor")
        } else {
            UserDefaults.standard.set(Color4Vu.backgroundColor, forKey: "PrimaryColor")
        }
        
        self.MainView?.SettingtTable.reloadData()
        
        PrimaryColor = UserDefaults.standard.color(forKey: "PrimaryColor")!
        
        DispatchQueue.main.async {
            self.removeFromSuperview()
//            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SplashViewController") as! SplashViewController
//            self.MainView!.navigationController?.pushViewController(vc, animated: true)
            
            self.MainView!.navigationController?.popToRootViewController(animated: true)
        }
        
        
    }

    
    
}
