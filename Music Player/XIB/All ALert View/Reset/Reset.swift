//
//  Reset.swift
//  Music Player
//
//  Created by ajayprasanth on 18/10/24.
//

import UIKit

class Reset: UIView {

    @IBOutlet weak var TitleLbl:UILabel!
    @IBOutlet weak var SubLbl:UILabel!
    @IBOutlet weak var BackgroundBtn:UIButton!
    @IBOutlet weak var ThemeBtn:UIButton!
    @IBOutlet weak var Confirm:UIButton!
    
    
    var SourceVu:UIViewController!
    
    var SelectedItem:Int = 0
    
    
    override func draw(_ rect: CGRect) {
        self.TitleLbl.text = "Are you sure to Reset? "
        self.SubLbl.text = "This action will reset the \nselected items"
        self.BackgroundBtn.setImage(UIImage(named: "RadioOnColor")!, for: .normal)
        self.ThemeBtn.setImage(UIImage(named: "RadioOffColor")!, for: .normal)
        DispatchQueue.main.async {
            self.layer.backgroundColor = UIColor.black.withAlphaComponent(0.6).cgColor
        }
        self.Confirm.backgroundColor = PrimaryColor
    }
    
    
    
    @IBAction func SelectBtn(_ sender:UIButton!) {
        switch sender.tag {
        case 0:
            self.BackgroundBtn.setImage(UIImage(named: "RadioOnColor")!, for: .normal)
            self.ThemeBtn.setImage(UIImage(named: "RadioOffColor")!, for: .normal)
            self.SelectedItem = 0
        default:
            self.BackgroundBtn.setImage(UIImage(named: "RadioOffColor")!, for: .normal)
            self.ThemeBtn.setImage(UIImage(named: "RadioOnColor")!, for: .normal)
            self.SelectedItem = 1
        }
    }
    
    
    
    
    @IBAction func Submit_Action(_ sender:UIButton!) {
        switch self.SelectedItem {
        case 0:
            // ===== BUG 3 FIX: Reset Background - Better error message =====
            // OLD BUGGY CODE - Generic "Try later" message for all errors:
            // do {
            //     try FileManager.default.removeItem(atPath: "BG.png".BackgroundImgUrl())
            //     DispatchQueue.main.async {
            //         self.SourceVu.view.makeToast("processing", duration: 2.0, position: .center)
            //     }
            //     DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
            //         self.SourceVu.view.makeToast("Background removed successfully", duration: 2.0, position: .center)
            //         App_Protocol.delegateBG?.setup()
            //         App_Protocol.delegatePlayer?.DidLoadImage()
            //         self.removeFromSuperview()
            //     }
            // } catch {
            //     self.SourceVu.view.makeToast("Try later", duration: 2.0, position: .center)
            // }
            //
            // NEW FIXED CODE - Check if background exists before trying to remove:
            let backgroundPath = "BG.png".BackgroundImgUrl()
            if FileManager.default.fileExists(atPath: backgroundPath) {
                do {
                    try FileManager.default.removeItem(atPath: backgroundPath)
                    DispatchQueue.main.async {
                        self.SourceVu.view.makeToast("processing", duration: 2.0, position: .center)
                    }
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
                        self.SourceVu.view.makeToast("Background removed successfully", duration: 2.0, position: .center)
                        App_Protocol.delegateBG?.setup()
                        App_Protocol.delegatePlayer?.DidLoadImage()
                        self.removeFromSuperview()
                    }
                } catch {
                    self.SourceVu.view.makeToast("Try later", duration: 2.0, position: .center)
                }
            } else {
                self.SourceVu.view.makeToast("You haven't set any background yet", duration: 2.0, position: .center)
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
                    self.removeFromSuperview()
                }
            }
            
        default:
            UserDefaults.standard.set(HexColorConvert.shared.hexStringToUIColor(hex: "DC3871"), forKey: "PrimaryColor")
            PrimaryColor = UserDefaults.standard.color(forKey: "PrimaryColor")!
            App_Protocol.delegatePlayer?.ColorReload()
//            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SplashViewController") as! SplashViewController
//            self.SourceVu.navigationController?.pushViewController(vc, animated: true)
            
            self.SourceVu.navigationController?.popToRootViewController(animated: true)
            
        }
    }
    
    
    
    
    @IBAction func Cancel_Action(_ sender:UIButton!) {
        self.removeFromSuperview()
    }
    
    

}
