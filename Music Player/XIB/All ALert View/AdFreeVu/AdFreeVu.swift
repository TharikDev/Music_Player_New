//
//  AdFreeVu.swift
//  Music Player
//
//  Created by ajayprasanth on 30/10/24.
//

import UIKit

class AdFreeVu: UIView {
    var sourceVu:PlayerMainViewController!
    
    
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
    
    
    
    @IBAction func Share_Action(_ sender:UIButton) {
        self.sharedTxt()
    }
    
    
    @IBAction func Later_Action(_ sender:UIButton) {
        self.removeFromSuperview()
    }
 
    
    func sharedTxt() {
        let shareTxt = "Hey Music Explorer! Time to amplify the joy. Your playlist, your vibe – share the app with friends and let the music connect us all! Play more songs @ \(APP_LINK)"
        let activityViewController = UIActivityViewController(activityItems: [shareTxt], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.sourceVu.view // so that iPads won't crash
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop, UIActivity.ActivityType.postToFacebook ]
        
        activityViewController.popoverPresentationController?.sourceRect = self.sourceVu.view.bounds
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: self.sourceVu.view.bounds.midX, y: self.sourceVu.view.bounds.maxY, width: 0, height: 0)
        
        self.sourceVu.present(activityViewController, animated: true, completion: nil)
        activityViewController.completionWithItemsHandler = { activity, success, items, error in
            if success {
                CoreDataModel.sharedInstance.deleteAllData(CDPaymentdateAPI)
                CoreDataModel.sharedInstance.coreDataInsertEndDate(CDPaymentdateAPI, endDate: Date.tomorrow.string(format: "dd-MM-yyyy"))
                DispatchQueue.main.asyncAfter(deadline: .now()+2, execute: {
                    App_Protocol.delegateHomeFuncs?.Verifypay()
                    UserDefaults.standard.setValue(Date.popupDate.string(format: "dd-MM-yyyy"), forKey: "Popupdate")
                    self.sourceVu.view.makeToast("Great, Ad-Free Unlocked!", duration: 2.0, position: .bottom)
                    self.removeFromSuperview()
                })
              } else {
                 self.sourceVu.view.makeToast("Sharing Cancelled", duration: 2.0, position: .bottom)
              }
        }
    }
    
    
}
