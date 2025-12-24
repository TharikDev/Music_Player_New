//
//  ThemeVu.swift
//  Music Player
//
//  Created by ajayprasanth on 29/10/24.
//

import UIKit

class ThemeVu: UIView {

    @IBOutlet weak var themeVu:UIView!
    @IBOutlet weak var themeVuTop:NSLayoutConstraint!
    
    @IBOutlet var ColorList: UICollectionView!
    @IBOutlet var WallpaperList: UICollectionView!
    @IBOutlet var QuotesList: UICollectionView!
    
    
    var wallpaperTitle:[String] = []
    var wallpaperCategory_id:[String] = []
    var wallpaperGallary_Api:[String] = []
    
    var SourceVC:UIViewController!
    
    var QuotesTitle:[String] = []
    var QuotesCategory_id:[String] = []
    var QuotesGallary_Api:[String] = []
    
    
    
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */

}
