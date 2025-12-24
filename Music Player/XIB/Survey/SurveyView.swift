//
//  SurveyView.swift
//  Music Player
//
//  Created by ajayprasanth on 27/12/24.
//

import UIKit

class SurveyView: UIView {

    var SourceVu: HomeViewController!
    
    override func draw(_ rect: CGRect) {
        
    }
    

    
    @IBAction func TakeSurvey_Action(_ sender: Any) {
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "Survey_FormViewController") as! Survey_FormViewController
        self.SourceVu.navigationController?.pushViewController(vc, animated: true)
        
        self.removeFromSuperview()
    }
    
    
    @IBAction func No_Action(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    
}
