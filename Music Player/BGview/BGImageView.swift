//
//  BGImageView.swift
//  Music Player
//
//  Created by ajayprasanth on 24/09/24.
//

import UIKit
import SDWebImage



class BGImageView: UIView, BGViewFucns {
    
    @IBOutlet var stageLabel:UILabel!
    @IBOutlet var stageImage:UIImageView!
    
//    var stageLabel = UILabel(frame:CGRect(x: 0, y: 0, width: ScreenWidth, height: ScreenHeight))
//    var stageImage = UIImageView(frame:CGRect(x: 0, y: 0, width: ScreenWidth, height: ScreenHeight))
    
    override func draw(_ rect: CGRect) {
        self.setup()
        App_Protocol.delegateBG = self 
    }
    
    func setup() {
        
        if let SourceIMage:UIImage = UIImage(contentsOfFile: "BG.png".BackgroundImgUrl()) {
              stageImage.image = SourceIMage
              stageImage.contentMode = .scaleAspectFill
        } else {
            for view in self.subviews {
                view.removeFromSuperview()
            }
        }
        
        stageLabel.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        
        self.addSubview(stageLabel)
        self.addSubview(stageImage)
        
        self.sendSubviewToBack(stageLabel)
        self.sendSubviewToBack(stageImage)
        
      
    }
    
    
}
    
    







//
//class BGImageView: UIView {
//
//    
//    var stageLabel = UILabel(frame:CGRect(x: 0, y: 0, width: ScreenWidth, height: ScreenHeight))
//    var stageImage = UIImageView(frame:CGRect(x: 0, y: 0, width: ScreenWidth, height: ScreenHeight))
//    override init(frame:CGRect) {
//     super.init(frame:frame)
//     setup()
//    }
//    required init?(coder aDecoder:NSCoder) {
//     super.init(coder:aDecoder)
//     setup()
//    }
//    func setup() {
//        
//      stageImage.image = UIImage(contentsOfFile: "BG.jpg".BackgroundImgUrl())
//      self.addSubview(stageLabel)
//      self.addSubview(stageImage)
//        
//        self.sendSubviewToBack(stageLabel)
//        self.sendSubviewToBack(stageImage)
//        
//        stageLabel.backgroundColor = UIColor.black.withAlphaComponent(0.8)
//      
//    }
//  }
//
//
//
//class BGImageView1: UIView {
//    
//    var stageLabel = UILabel(frame:CGRect(x: 0, y: 0, width: ScreenWidth, height: ScreenHeight))
//    var stageImage = UIImageView(frame:CGRect(x: 0, y: 0, width: ScreenWidth, height: ScreenHeight))
//    
//    override func draw(_ rect: CGRect) {
//        self.setup()
//    }
//    
//    func setup() {
//        
//      stageImage.image = UIImage(contentsOfFile: "BG.jpg".BackgroundImgUrl())
//        stageImage.contentMode = .scaleAspectFit
//      self.addSubview(stageLabel)
//      self.addSubview(stageImage)
//        
//        self.sendSubviewToBack(stageLabel)
//        self.sendSubviewToBack(stageImage)
//        
//        stageLabel.backgroundColor = UIColor.black.withAlphaComponent(0.8)
//      
//    }
//    
//}
//    
//    
//

