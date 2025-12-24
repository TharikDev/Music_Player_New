//
//  currentWindow.swift
//  Music Player
//
//  Created by ajayprasanth on 03/10/24.
//

import UIKit

class currentWindow: NSObject {

    static let sharedInstance = currentWindow()

    
    func LastScreenFunc() {
        let keyWindow = UIApplication.shared.connectedScenes
                        .map({$0 as? UIWindowScene})
                        .compactMap({$0})
                        .first?.windows
                        .filter({$0.isKeyWindow}).first
                
                    guard let window = keyWindow else { return }

        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()) {
            self.ControllerAcces(window: window)
            
        }

    }
    
    
    func ControllerAcces(window: UIWindow) {
        
          switch window.rootViewController?.children.last {
          case is MainPlayerViewController:
              let jdv = window.rootViewController?.children.last as! MainPlayerViewController
              jdv.dismiss(animated: true, completion: nil)
              break
          default:
              break
          }
      }
    
    
}
