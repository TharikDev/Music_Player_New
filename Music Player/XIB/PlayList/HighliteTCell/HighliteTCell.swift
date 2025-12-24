//
//  HighliteTCell.swift
//  Smart Bible
//
//  Created by ajayprasanth on 09/08/23.
//

import UIKit

class HighliteTCell: UITableViewCell {

    @IBOutlet weak var FolderNAme: UILabel!
    @IBOutlet weak var FolderSongs: UILabel!
//    @IBOutlet weak var CellVu: UIView!
    
    @IBOutlet weak var Slid1: UILabel!
    @IBOutlet weak var Slid2: UILabel!
    @IBOutlet weak var MusicImage: UIImageView!

    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
