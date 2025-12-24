//
//  Alert_Vu.swift
//  Music Player
//
//  Created by ajayprasanth on 30/10/24.
//

import UIKit

class Alert_Vu: UIView {

    var sourceVu:ThemeViewController!
    @IBOutlet weak var AlertView:UIView!
    
    override func draw(_ rect: CGRect) {
        self.backgroundColor = .clear
        UIView.animate(withDuration: 0.3, animations: {
            self.backgroundColor = .black.withAlphaComponent(0.5)
        },
        completion: { _ in
            self.AlertView.isHidden = false
        })
    }
    
      
    @IBAction func Apply_Action(_ sender:UIButton) {
        
        do {
            try FileManager.default.removeItem(atPath: "BG.png".BackgroundImgUrl())
                    DispatchQueue.main.async {
                        self.sourceVu.view.makeToast("processing", duration: 2.0, position: .center)
                    }
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
                        self.sourceVu.view.makeToast("Background removed successfully", duration: 2.0, position: .center)
                        App_Protocol.delegateBG?.setup()
                        App_Protocol.delegatePlayer?.DidLoadImage()
                        App_Protocol.delegateSetting?.setColor()
                        App_Protocol.delegatePlayer?.ColorReload()
                        self.sourceVu.ColorList.reloadData()
                        self.sourceVu.DefaultImg.isHidden = false
                            UserDefaults.standard.set(HexColorConvert.shared.hexStringToUIColor(hex: "DC3871"), forKey: "PrimaryColor")
                            PrimaryColor = UserDefaults.standard.color(forKey: "PrimaryColor")!
                        self.removeFromSuperview()
                   }
          } catch {
              UserDefaults.standard.set(HexColorConvert.shared.hexStringToUIColor(hex: "DC3871"), forKey: "PrimaryColor")
              PrimaryColor = UserDefaults.standard.color(forKey: "PrimaryColor")!
              App_Protocol.delegateSetting?.setColor()
              App_Protocol.delegatePlayer?.ColorReload()
              self.sourceVu.ColorList.reloadData()
              self.sourceVu.DefaultImg.isHidden = false
        }
        
        
        self.removeFromSuperview()
    }
    
    @IBAction func Cancel_Action(_ sender:UIButton) {
        self.removeFromSuperview()
    }
    
    

}
