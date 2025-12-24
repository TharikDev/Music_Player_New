//
//  subscriptionInfo.swift
//  Music Player
//
//  Created by ajayprasanth on 08/10/24.
//

import UIKit

class subscriptionInfo: UIView {

    @IBOutlet weak var SubscriptionInfo: UILabel!
    
    
    
    override func draw(_ rect: CGRect) {
        
        var ValidityInfo = CoreDataModel.sharedInstance.GetValidituInfo(entity: CDPaymentdateAPI)
        
        
        if ValidityInfo.components(separatedBy: "/")[1] != SUBSCRIPTIONID_LifeTime {
            var enddate = CoreDataModel.sharedInstance.GetEndDate(entity: CDPaymentdateAPI)
            if enddate == "" {
                enddate = Date().string(format: "dd-MM-yyyy")
            }
            
            let showDate1 = GetReceptKey.shared.convertData(date: enddate)
            let diff = showDate1.interval(ofComponent: .day, fromDate: Date())
            let newfont:UIFont = UIFont.systemFont(ofSize: 20, weight: UIFont.Weight.semibold)
        
        self.SubscriptionInfo.text = "Your subscription renewal is just \n\(diff+1) day(s) away!\n\nEnsure to enjoy uninterrupted access as \nit expires on [\(enddate.replacingOccurrences(of: "-", with: "/"))]."
        } else {
            self.SubscriptionInfo.text = "You have access to that tool for the LIFETIME of the product."
            self.SubscriptionInfo.font = UIFont.systemFont(ofSize: 20, weight: UIFont.Weight.semibold)
        }
        
        
    }

    
    
    func attributedText(withString string: String, boldString: String, boldString2: String, font: UIFont) -> NSAttributedString {
      let attributedString = NSMutableAttributedString(string: string,
                                                 attributes: [NSAttributedString.Key.font: font])
      let boldFontAttribute: [NSAttributedString.Key: Any] = [NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: font.pointSize)]
        
        let attrs2 = [NSAttributedString.Key.font : UIFont.boldSystemFont(ofSize: 14), NSAttributedString.Key.foregroundColor : UIColor.white]
        
        let paragraphStyle = NSMutableParagraphStyle()
          paragraphStyle.lineSpacing = 5
          
        
        let attributedString2 = NSMutableAttributedString(string:boldString2, attributes:attrs2)
        let range = (string as NSString).range(of: boldString, options: .caseInsensitive)
        
        attributedString.addAttribute(NSAttributedString.Key.paragraphStyle, value:paragraphStyle, range:range)
        attributedString.addAttribute(.foregroundColor, value: UIColor.white as Any, range: range)
        attributedString.addAttributes(boldFontAttribute, range: range)
        attributedString.append(attributedString2)
      return attributedString
    }
    
    
    
    

    @IBAction func Close_Action(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    
    
    
}
