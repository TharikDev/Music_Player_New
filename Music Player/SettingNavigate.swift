//
//  SettingNavigate.swift
//  Music Player
//
//  Created by ajayprasanth on 21/02/24.
//


import UIKit

class SettingNavigate: NSObject {
    static let sharedInstance = SettingNavigate()
     
    func settingsNavigate() {
        if let url = URL(string:UIApplication.openSettingsURLString) {
            if UIApplication.shared.canOpenURL(url) {
                if #available(iOS 10.0, *) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                } else {
                    UIApplication.shared.openURL(url)
                }
            }
        }
    }
    
    
    
   
    
    
}
