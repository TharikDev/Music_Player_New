//
//  MusicTableViewCell.swift
//  Music Player
//
//  Created by ajayprasanth on 02/11/23.
//

import UIKit

class MusicTableViewCell: UITableViewCell {
    
    @IBOutlet weak var SongsLbl: UILabel!
    @IBOutlet weak var SongsSubLbl: UILabel!
    @IBOutlet weak var SongTime: UILabel!
    @IBOutlet weak var SongImage: UIImageView!
    
    @IBOutlet weak var MusicImage: UIImageView!
    @IBOutlet weak var MenuBtn: UIButton!
    @IBOutlet weak var MenuBtnImg: UIImageView!
    
    @IBOutlet weak var SelectedImg: UIImageView!
    
    
    @IBOutlet var FavImage: UIImageView!
    @IBOutlet var FavSong: UILabel!
    
    @IBOutlet weak var Slid1: UILabel!
    @IBOutlet weak var Slid2: UILabel!
    
    

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
