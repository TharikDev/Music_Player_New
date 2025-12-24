//
//  Cutterplayer.swift
//  Music Player
//
//  Created by ajayprasanth on 23/10/24.
//

import UIKit
import MediaPlayer

class Cutterplayer: NSObject {
 static let sharedInstance = Cutterplayer()
    
    var playerItem:AVPlayerItem? = nil
    var player: AVPlayer?
    
    
    func InitPlay(SongDetail:SongInfo) {
        self.playerItem = AVPlayerItem(url: SongDetail.SongURL)
        self.player = AVPlayer(playerItem: self.playerItem)
        NotificationCenter.default.addObserver(self, selector: #selector(playerDidFinishPlaying), name: .AVPlayerItemDidPlayToEndTime, object: self.player?.currentItem)
        DispatchQueue.main.async {
            self.player!.play()
        }
    }
    
    
    
    func playerCurrentUrl(player : AVPlayer) -> URL? {
        return ((player.currentItem?.asset) as? AVURLAsset)?.url
    }
    
    
    
    @objc func playerDidFinishPlaying(note: NSNotification) {
        NotificationCenter.default.removeObserver(self)
        DispatchQueue.main.asyncAfter(deadline: .now()+0.3, execute: {
            App_Protocol.delegateHomeFuncs?.reloadTable()
        })
     }
    
    
}
