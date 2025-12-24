//
//  CustomSleepSlider.swift
//  Music Player
//
//  Created by ajayprasanth on 09/04/24.
//

import UIKit

class CustomSleepSlider: UISlider {
    @IBInspectable var trackHeight: CGFloat = 3
     
     @IBInspectable var thumbRadius: CGFloat = 10
     
     private lazy var thumbView: UIView = {
         let thumb = UIView()
         thumb.backgroundColor = PrimaryColor
         thumb.layer.borderWidth = 0.4
         thumb.layer.borderColor = UIColor.darkGray.cgColor
         return thumb
     }()
     
     override func awakeFromNib() {
         super.awakeFromNib()
         let thumb = thumbImage(radius: thumbRadius)
         setThumbImage(thumb, for: .normal)
         setThumbImage(thumb, for: .highlighted)
     }
     
     private func thumbImage(radius: CGFloat) -> UIImage {
         thumbView.frame = CGRect(x: 0, y: radius / 2, width: radius, height: radius)
         thumbView.layer.cornerRadius = radius / 2
         
         let renderer = UIGraphicsImageRenderer(bounds: thumbView.bounds)
         return renderer.image { rendererContext in
             thumbView.layer.render(in: rendererContext.cgContext)
         }
     }
     
     override func trackRect(forBounds bounds: CGRect) -> CGRect {
         var newRect = super.trackRect(forBounds: bounds)
         newRect.size.height = trackHeight
         return newRect
     }
     
 }
