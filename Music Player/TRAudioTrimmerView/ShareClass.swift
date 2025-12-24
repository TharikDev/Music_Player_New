//
//  ShareClass.swift
//  Invitation Maker
//
//  Created by ajayprasanth on 06/09/24.
//

import UIKit

class ShareClass: NSObject {

     static let shared = ShareClass()
    
    func sharedImage(ShareVerseImageURL:URL, sourceVc:UIViewController) {
        
        let activityViewController = UIActivityViewController(activityItems: [ShareVerseImageURL], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = sourceVc.view // so that iPads won't crash
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop, UIActivity.ActivityType.postToFacebook ]

        activityViewController.popoverPresentationController?.sourceRect = sourceVc.view.bounds
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: sourceVc.view.bounds.midX, y: sourceVc.view.bounds.maxY, width: 0, height: 0)

        sourceVc.present(activityViewController, animated: true, completion: nil)
        activityViewController.completionWithItemsHandler = { activity, success, items, error in
            FileManager.default.clearTmpDirectory()
        }
    }
    
    
    
    
    func shared(Link:String, sourceVc:UIViewController) {
        let text = Link
        let textShare = [ text ]
        let activityViewController = UIActivityViewController(activityItems: textShare as [Any] , applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = sourceVc.view
        activityViewController.popoverPresentationController?.sourceRect = sourceVc.view.bounds
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: sourceVc.view.bounds.midX, y: sourceVc.view.bounds.maxY, width: 0, height: 0)
        sourceVc.present(activityViewController, animated: true, completion: nil)
    }
    
}
