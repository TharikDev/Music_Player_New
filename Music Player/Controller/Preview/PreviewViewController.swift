//
//  PreviewViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 29/10/24.
//

import UIKit
import SwiftUI

class PreviewViewController: UIViewController {

    @IBOutlet weak var ImageBg: UIView!
    
    var imageurl:String = ""
    var imageData:Data!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        self.InitEditorview()
    }
    
    
    @IBAction func Back(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }

    
    @IBAction func ApplyBG_Action(_ sender:UIButton) {
        DispatchQueue.main.async {
            if let image:UIImage = UIImage(data: self.imageData) {
                image.saveToDocumentsAdPNG(filename:"BG.png")
                DispatchQueue.main.async {
                    self.view.makeToast("Processing", duration: 2.0, position: .center)
                }
                
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
                    self.view.makeToast("App Background Set!", duration: 2.0, position: .center)
                    App_Protocol.delegatePlayer?.DidLoadImage()
                    
                    // ===== BUG 4 FIX: Wallpapers - Ad loader showing without ad =====
                    // OLD BUGGY CODE - Always showed loader even when ad wasn't ready:
                    // if PaymentHistory.sharedInstance.paymentInfo() {
                    //     loaderProgress.shared.callVu(SourceVu: (UIApplication.shared.keyWindow?.rootViewController)!,adtype: "Reward_Interstitial_AD")
                    // }
                    //
                    // NEW FIXED CODE - Only show loader when online (loader handles ad availability):
                    if PaymentHistory.sharedInstance.paymentInfo() {
                        if NetworkManager.sharedInstance.isConnectedToInternet() {
                            loaderProgress.shared.callVu(SourceVu: (UIApplication.shared.keyWindow?.rootViewController)!,adtype: "Reward_Interstitial_AD")
                        }
                    }
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1.0) {
                        self.navigationController?.popViewController(animated: true)
                    }
                }
                
            } else {
                self.view.makeToast("Try Later", duration: 2.0, position: .center)
            }
        }
    }
    
    
    
    func InitEditorview() {
            
        DispatchQueue.main.async {
            @State var imageWidth : CGFloat = self.ImageBg.frame.width
            @State var imageHeight:CGFloat = self.ImageBg.frame.height
            @State var imagemainurl:Data = self.imageData
            
            let vc = UIHostingController(rootView: PreviewImage(imageWidth: $imageWidth, imageHeight: $imageHeight, imageData: $imagemainurl))
                    let swiftuiView = vc.view!
                        swiftuiView.translatesAutoresizingMaskIntoConstraints = false
                        swiftuiView.backgroundColor = UIColor.clear

                    self.addChild(vc)
                    self.ImageBg.addSubview(swiftuiView)
                    
                    NSLayoutConstraint.activate([
                        swiftuiView.centerXAnchor.constraint(equalTo: self.ImageBg.centerXAnchor),
                        swiftuiView.centerYAnchor.constraint(equalTo: self.ImageBg.centerYAnchor),
                    ])
                    
                    vc.didMove(toParent: self)
        }
}
    
    
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
