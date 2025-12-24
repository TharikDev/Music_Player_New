//
//  ImageCollectionViewCell.swift
//  Smart Bible
//
//  Created by ajayprasanth on 02/09/23.
//

import UIKit

class ImageCollectionViewCell: UICollectionViewCell {
    
//    @IBOutlet weak var ImgHeight:NSLayoutConstraint!
    @IBOutlet weak var ImgFrame: UIView!
    @IBOutlet weak var Img: UIImageView!
    
    
    @IBOutlet weak var InImgTop:NSLayoutConstraint!
    @IBOutlet weak var InImgBottom: NSLayoutConstraint!
    
    @IBOutlet weak var Txtheight:NSLayoutConstraint!
    
    @IBOutlet weak var VerseTxt: UILabel!
    @IBOutlet weak var VerseTitle: UILabel!
    
    @IBOutlet weak var ListTitle: UILabel!
    
    @IBOutlet weak var DeleteVu: UIView!
    @IBOutlet weak var ShareVu: UIView!
    @IBOutlet weak var ADView: UIView!
    
    
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    
     
}
