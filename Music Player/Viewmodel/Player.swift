//
//  Player.swift
//  Music Player
//
//  Created by ajayprasanth on 02/11/23.
//

import UIKit
import AVFoundation
import MediaPlayer


class Player: NSObject {
    
static let sharedInstance = Player()
    
    var playerItem:AVPlayerItem? = nil
    var player: AVPlayer?
    var AudioIndex:Int = 0
    var PlayerStoped:Bool = true
    var CurrentPlayingSong:SongInfo?
    
     
    func getDocumentsDirectory() -> NSString {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let documentsDirectory = paths[0]
        return documentsDirectory as NSString
    }


    func InitPlay(SongDetail:SongInfo) {
        self.playerItem = AVPlayerItem(url: SongDetail.SongURL)
        self.player = AVPlayer(playerItem: self.playerItem)
        self.player?.usesExternalPlaybackWhileExternalScreenIsActive = false
        self.PlayerStoped = false
        NotificationCenter.default.addObserver(self, selector: #selector(playerDidFinishPlaying), name: .AVPlayerItemDidPlayToEndTime, object: self.player?.currentItem)
        CurrentPlayingSong = SongDetail
        
        DispatchQueue.main.async {
            
            self.player!.play()
            
            
            PlayerBackground.sharedInstance.InitplayerBackground()

//            PlayerBackground.sharedInstance.setupAudioSession()
            PlayerBackground.sharedInstance.PlayerCommandClear()
            PlayerBackground.sharedInstance.setupNowPlaying(SongDetail:SongDetail)
            PlayerBackground.sharedInstance.setupRemoteCommandCenter()
//            PlayerBackground.sharedInstance.setAudioSeccion()
             
//            PlayerBackground.sharedInstance.setupRemoteCommandCenter()
            
            DispatchQueue.main.async {
                if let value:Float = Float(SpeedSelected.replacingOccurrences(of: "x", with: "")) {
                    Player.sharedInstance.player?.rate = value
                }
//                App_Protocol.delegateHomeFuncs?.reloadTable()
            }
            
        }
    }
    
    
    func NextPreviousInitPlay(SongDetail:SongInfo) {
        self.playerItem = AVPlayerItem(url: SongDetail.SongURL)
        self.player = AVPlayer(playerItem: self.playerItem)
        
        self.PlayerStoped = false
        
        NotificationCenter.default.addObserver(self, selector: #selector(playerDidFinishPlaying), name: .AVPlayerItemDidPlayToEndTime, object: self.player?.currentItem)
        
        DispatchQueue.main.async {
            PlayerBackground.sharedInstance.PlayerCommandClear()
            PlayerBackground.sharedInstance.setupNowPlaying(SongDetail:SongDetail)
            PlayerBackground.sharedInstance.setupRemoteCommandCenter()
//            PlayerBackground.sharedInstance.setupAudioSession()
        }
    }
    
    
    
    
    func playerCurrentUrl(player : AVPlayer) -> URL? {
        return ((player.currentItem?.asset) as? AVURLAsset)?.url
    }
    
    
    
    @objc func playerDidFinishPlaying(note: NSNotification) {
        
        
        App_Protocol.delegateHomeFuncs?.reloadTable()
        
        DispatchQueue.background(background: {
             
            DispatchQueue.main.async {
                App_Protocol.delegatePlayer?.PlaySelectedUpdate(index: self.AudioIndex)
                App_Protocol.delegatePlayerPopFuncs?.Refresh(AudioIndex: self.AudioIndex)
                
                self.AudioIndex = CurrentPlaylist.map({$0.SongURL}).firstIndex(of: Player.sharedInstance.playerCurrentUrl(player: Player.sharedInstance.player!)!)!
                
                NotificationCenter.default.removeObserver(self)
                
                switch UserDefaults.standard.string(forKey: "Repeat") ?? "Repeat" {
                case "Repeat":
                    
                    if self.AudioIndex < CurrentPlaylist.count-1 {
                        self.AudioIndex = self.AudioIndex+1
                    } else {
                        self.AudioIndex = 0
                    }
                case "RepeatOnce":
                    self.AudioIndex = self.AudioIndex
                default:
                    if self.AudioIndex < CurrentPlaylist.count-1 {
                        self.AudioIndex = self.AudioIndex+1
                    } else {
                        self.AudioIndex = 0
                        self.PlayerStoped = true
                        App_Protocol.delegatePlayer?.ReSet(index: self.AudioIndex)
                        App_Protocol.delegatePlayerPopFuncs?.ReSet(AudioIndex:self.AudioIndex)
                        return
                    }
                    break
                }
                
                    switch UserDefaults.standard.string(forKey: "CurrentController") ?? "PlayerMainViewController" {
                    case "PlayerMainViewController":
                        App_Protocol.delegatePlayer?.PlaySelected(index: self.AudioIndex, selectedItem: self.AudioIndex, ListedSongInfo: CurrentPlaylist)
                        break
                    case "MainPlayerViewController":
                        App_Protocol.delegatePlayerPopFuncs?.RepeatSong(AudioIntex: self.AudioIndex)
                        break
                    default:
                        App_Protocol.delegatePlayer?.PlaySelected(index: self.AudioIndex, selectedItem: self.AudioIndex, ListedSongInfo: CurrentPlaylist)
                        break
                    }
//                } else {
//                    self.PlayerStoped = true
//                }
            }
        }, completion:{
            
        })
        
        
//        App_Protocol.delegatePlayer?.PlaySelectedUpdate(index: self.AudioIndex)
//        App_Protocol.delegatePlayerPopFuncs?.Refresh(AudioIndex: self.AudioIndex)
//        
//        self.AudioIndex = CurrentPlaylist.map({$0.SongURL}).firstIndex(of: Player.sharedInstance.playerCurrentUrl(player: Player.sharedInstance.player!)!)!
//         
//        DispatchQueue.main.async {
//            NotificationCenter.default.removeObserver(self)
//            
//            switch UserDefaults.standard.string(forKey: "Repeat") ?? "Repeat" {
//            case "Repeat":
//                if self.AudioIndex < CurrentPlaylist.count-1 {
//                    self.AudioIndex = self.AudioIndex+1
//                } else {
//                    self.AudioIndex = 0
//                    print("Repeat")
//                }
//            case "RepeatOnce":
//                self.AudioIndex = self.AudioIndex
//            default:
//                break
//            }
//            
//            if UserDefaults.standard.string(forKey: "Repeat") != "repeatDisable" {
//                switch UserDefaults.standard.string(forKey: "CurrentController") ?? "PlayerMainViewController" {
//                case "PlayerMainViewController":
//                    App_Protocol.delegatePlayer?.PlaySelected(index: self.AudioIndex, selectedItem: self.AudioIndex, ListedSongInfo: CurrentPlaylist)
//                    break
//                    
//                case "MainPlayerViewController":
//                    App_Protocol.delegatePlayerPopFuncs?.RepeatSong(AudioIntex: self.AudioIndex)
//                    break
//                default:
//                    break
//                }
//            } else {
//                self.PlayerStoped = true
//            }
//        }
    }
 
    
    
    
    func playinfo(Url:URL) -> SongInfo {
        
        let playerItems = AVPlayerItem(url: Url)
        
        var song = SongInfo(Artist: "", AlbumName: "", Duration: "", Author: "", Contributor: "", Copyrights: "", CreationDate: "", Creator: "", AudioTitle: "", artwork: UIImage(named: "logo")!, SongURL: Url, FavSong: false)
        
        
        let asset = AVAsset(url: Url)
        let durationTime = CMTimeGetSeconds (asset.duration)
        let (hours, minutes, seconds) = secondsToHoursMinutesSeconds(Int(Double(durationTime)))
        
        song.Duration = "\(hours == 0 ? String(format: "%02i:%02i",Int(minutes),Int(seconds)):String(format: "%02i:%02i:%02i",Int(hours),Int(minutes),Int(seconds)))"
        
        
        let metadataList = playerItems.asset.commonMetadata
        
        if metadataList.count == 0 {
            song.AlbumName = "<Unknown>"
            song.AudioTitle = Url.lastPathComponent.replacingOccurrences(of: Url.pathExtension, with: "")
            song.Artist = "<Unknown>"
            song.Author = "<Unknown>"
            song.Contributor = "<Unknown>"
            song.Copyrights = "<Unknown>"
            song.CreationDate = ""
            song.Creator = "<Unknown>"
            song.artwork = UIImage(named: "logo")!
            
        } else {
            for item in metadataList {
                
                switch item.commonKey {
                case AVMetadataKey.commonKeyArtist:
                    song.Artist = item.stringValue!
                    
                case AVMetadataKey.commonKeyAlbumName:
                    song.AlbumName = item.stringValue!
                    
                case AVMetadataKey.commonKeyAuthor:
                    song.Author = item.stringValue!
                    
                case AVMetadataKey.commonKeyContributor:
                    song.Contributor = item.stringValue!
                    
                case AVMetadataKey.commonKeyCopyrights:
                    song.Copyrights = item.stringValue!
                    
                case AVMetadataKey.commonKeyCreationDate:
                    song.CreationDate = item.stringValue!
                    
                case AVMetadataKey.commonKeyCreator:
                    song.Creator = item.stringValue!
                    
                case AVMetadataKey.commonKeyTitle:
                    song.AudioTitle = item.stringValue!
                    
                case AVMetadataKey.commonKeyArtwork:
                    if let audioImage = UIImage(data: (item.value as! NSData) as Data) {
                        song.artwork = audioImage
                     }
                    
                default:
                    break
                }
            }
        }
        
        return song
    }
    
    
    
    
    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    
    func playinfoTest(Url:URL, completion:@escaping (_ results:SongInfo, _ error:Error?) -> ()) {
            
        
        let playerItems = AVPlayerItem(url: Url)
        
        var song = SongInfo(Artist: "", AlbumName: "", Duration: "", Author: "", Contributor: "", Copyrights: "", CreationDate: "", Creator: "", AudioTitle: "", artwork: UIImage(named: "logo")!, SongURL: Url, FavSong: false)
        
        
        
        let asset = AVAsset(url: Url)
        let durationTime = CMTimeGetSeconds (asset.duration)
        let (hours, minutes, seconds) = secondsToHoursMinutesSeconds(Int(Double(durationTime)))
        
        song.Duration = "\(hours == 0 ? String(format: "%02i:%02i",Int(minutes),Int(seconds)):String(format: "%02i:%02i:%02i",Int(hours),Int(minutes),Int(seconds)))"
        
        
        let metadataList = playerItems.asset.commonMetadata
        for item in metadataList {
            
            switch item.commonKey {
            case AVMetadataKey.commonKeyArtist:
                song.Artist = item.stringValue!
                
            case AVMetadataKey.commonKeyAlbumName:
                song.AlbumName = item.stringValue!
                
            case AVMetadataKey.commonKeyAuthor:
                song.Author = item.stringValue!
                
            case AVMetadataKey.commonKeyContributor:
                song.Contributor = item.stringValue!
                
            case AVMetadataKey.commonKeyCopyrights:
                song.Copyrights = item.stringValue!
                
            case AVMetadataKey.commonKeyCreationDate:
                song.CreationDate = item.stringValue!
                
            case AVMetadataKey.commonKeyCreator:
                song.Creator = item.stringValue!
                
            case AVMetadataKey.commonKeyTitle:
                song.AudioTitle = item.stringValue!
                
            case AVMetadataKey.commonKeyArtwork:
                if let audioImage = UIImage(data: (item.value as! NSData) as Data) {
                    song.artwork = audioImage
                 }
                
            default:
                break
            }
        }
        
        completion(song, nil)
    }
    
    
    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

    
    
    func secondsToHoursMinutesSeconds(_ seconds: Int) -> (Int, Int, Int) {
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    
    
    func urlOfCurrentlyPlayingInPlayer(player : AVPlayer) -> URL? {
        return ((player.currentItem?.asset) as? AVURLAsset)?.url
    }
    
    
    
}



struct SongInfo {
    
    var Artist: String
    var AlbumName: String
    var Duration: String
    var Author: String
    var Contributor: String
    var Copyrights: String
    var CreationDate: String
    var Creator: String
    var AudioTitle: String
    var artwork: UIImage
    var SongURL: URL
    var FavSong: Bool
    
}







extension AVPlayer {
    var isPlaying: Bool {
        return rate != 0 && error == nil
    }
}


