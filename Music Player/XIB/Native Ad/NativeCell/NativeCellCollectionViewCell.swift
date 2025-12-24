//
//  NativeCellCollectionViewCell.swift
//  Smart Bible
//
//  Created by ajayprasanth on 05/01/24.
//

import UIKit

class NativeCellCollectionViewCell: UICollectionViewCell {

    var SourceVc:UIViewController!
    override func awakeFromNib() {
        super.awakeFromNib()
        Xib_Support().TestAdView_PopupXIBVu(MainVu: self, SourceVc: SourceVc)
    }

}

