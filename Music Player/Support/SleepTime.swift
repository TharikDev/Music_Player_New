//
//  SleepTime.swift
//  Music Player
//
//  Created by ajayprasanth on 10/04/24.
//

import UIKit

class SleepTime: NSObject {
      static let sharedInstance = SleepTime()
    var timer: Timer?
    var totalTime:Double = UserDefaults.standard.double(forKey: "SavedSleepTime")
    let SleeptimerAlertXIB = SleeptimerAlert.fromNib(named: "SleeptimerAlert")
    
    func startOtpTimer() {
        self.timer?.invalidate()
        self.timer = nil
        if UserDefaults.standard.double(forKey: "SavedSleepTime") == 0 {
            self.totalTime = 300
            UserDefaults.standard.setValue(300, forKey: "SavedSleepTime")
        } else {
            self.totalTime = UserDefaults.standard.double(forKey: "SavedSleepTime")
        }
        
          DispatchQueue.main.async {
              self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.updateTimer), userInfo: nil, repeats: true)
          }
       }
    
    @objc func updateTimer() {
           if totalTime > 0 {
               print("totalTime :",totalTime)
//               if totalTime == 60 {
//                   if let keyWindow = UIWindow.key {
//                       Xib_Support().SleeptimerAlertXIBPreView(MainVu: keyWindow.rootViewController!)
//                       DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.5) {
//                           if App_Protocol.delegateSleepProtocol == nil {
//                               App_Protocol.delegatePlayerPopFuncs?.SleepPopup()
//                           }
//                       }
//                   }
//               } else if totalTime < 60 {
//                   App_Protocol.delegateSleepProtocol?.AlertTimeRefresh(Time:Int(totalTime))
//               }
               totalTime -= 1
               
           } else {
               // ===== BUG 13 FIX: Sleep timer not stopping playback =====
               // OLD BUGGY CODE - Called non-existent .stop() method:
               // if let timer:Timer = self.timer {
               //     self.timer?.invalidate()
               //     self.timer = nil
               //     DispatchQueue.main.async {
               //         Player.sharedInstance.player?.pause()
               //         Player.sharedInstance.player?.stop()  // <-- This method doesn't exist!
               //         App_Protocol.delegatePlayer?.PlayerUpdate()
               //         App_Protocol.delegatePlayerPopFuncs?.playerUpdate()
               //     }
               // }
               //
               // NEW FIXED CODE - Properly pause and reset state:
               if let timer:Timer = self.timer {
                   self.timer?.invalidate()
                   self.timer = nil
                   DispatchQueue.main.async {
                       Player.sharedInstance.player?.pause()
                       SleepSwitch = false
                       App_Protocol.delegatePlayer?.PlayerUpdate()
                       App_Protocol.delegatePlayerPopFuncs?.playerUpdate()
                   }
               }
           }
       }
        
    
    func stopTimer() {
        self.timer?.invalidate()
        self.timer = nil
    }
    
    
}





extension UIWindow {
    static var key: UIWindow? {
        if #available(iOS 13, *) {
            return UIApplication.shared.windows.first { $0.isKeyWindow }
        } else {
            return UIApplication.shared.keyWindow
        }
    }
}


