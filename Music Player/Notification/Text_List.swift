//
//  Text_List.swift
//  Audio Bible
//
//  Created by ajayprasanth on 15/10/21.
//

import UIKit

class Text_List: NSObject {
     
    
    static let sharedInstance = Text_List()

    
    func AlertList() {
        
        if let path = Bundle.main.path(forResource: "NotificationList", ofType: "json") {
            do {
                AlertTitle.removeAll()
                AlertContent.removeAll()
                
                  let data = try Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
                  let jsonResult = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves)
                  let jsonOutput = jsonResult as! Array<AnyObject>
                
                for i in 0 ..< jsonOutput.count {
                    let FontInto = jsonOutput[i]
                    AlertTitle.append(FontInto["Title"] as! String)
                    AlertContent.append(FontInto["Content"] as! String)
                }
                
              } catch {
                print(error.localizedDescription)
            }
        }
    }
    
    
}



