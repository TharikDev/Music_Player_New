//
//  PlayerBackground.swift
//  Music Player
//
//  Created by ajayprasanth on 23/02/24.
//

import UIKit
import AVFoundation
import MediaPlayer

class PlayerBackground: NSObject {

    static let sharedInstance = PlayerBackground()
    let commandCenter = MPRemoteCommandCenter.shared()
    
    
    
    func PlayerCommandClear() {
        commandCenter.playCommand.removeTarget(nil)
        commandCenter.pauseCommand.removeTarget(nil)
        commandCenter.nextTrackCommand.removeTarget(nil)
        commandCenter.previousTrackCommand.removeTarget(nil)
        commandCenter.changePlaybackPositionCommand.removeTarget(nil)
    }
    
    
    
    
    
    func InitplayerBackground() {
        // ===== BUG 11 FIX: Lock screen music controls not showing =====
        // OLD BUGGY CODE - Audio session was completely commented out:
        // (All audio session setup was commented, preventing lock screen controls)
//        let audioSession = AVAudioSession.sharedInstance()
//        try? audioSession.setCategory(.playback, mode: .default, options: .allowAirPlay)
//        try? audioSession.setCategory(.playback, options: [.mixWithOthers, .allowAirPlay])
//        try? audioSession.setCategory(.playback, mode: .default, options: [.allowAirPlay, .mixWithOthers])
//        try? audioSession.setActive(true)
        
//        let audioSession = AVAudioSession.sharedInstance()
////        try? audioSession.setCategory(.playback, options: .allowAirPlay)
//        try? audioSession.setCategory(.playback)
//        try? audioSession.setActive(true)
        
        // NEW FIXED CODE - Enabled audio session for lock screen/control center:
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setCategory(.playback, mode: .default, options: [.allowAirPlay])
        try? audioSession.setActive(true)
    }

    
    // MARK: - init Player info
     
     func setupNowPlaying(SongDetail:SongInfo) {
         
         var nowPlayingInfo = [String : Any]()
         let albumArt = MPMediaItemArtwork(image: SongDetail.artwork)
         
         nowPlayingInfo[MPMediaItemPropertyTitle] = SongDetail.AudioTitle
         nowPlayingInfo[MPMediaItemPropertyArtist] = SongDetail.Artist
         nowPlayingInfo[MPMediaItemPropertyArtwork] = albumArt
         
         nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = Player.sharedInstance.playerItem?.currentTime().seconds
         nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = Player.sharedInstance.playerItem?.asset.duration.seconds
         nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = Player.sharedInstance.player?.rate
         
         // Set the metadata
         MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
         MPNowPlayingInfoCenter.default().playbackState = .playing
         
     }
    
     
    
    // MARK: - Remote command Media player
    
    func setupRemoteCommandCenter() {
         
        let AudioIndex = CurrentPlaylist.map({$0.SongURL}).firstIndex(of: Player.sharedInstance.playerCurrentUrl(player: Player.sharedInstance.player!)!)!
        var value = 0
        
                
        commandCenter.changePlaybackPositionCommand.isEnabled = true
        commandCenter.changePlaybackPositionCommand.addTarget(handler: { (event) in
            if let event = event as? MPChangePlaybackPositionCommandEvent {
                
                let seconds : Int64 = Int64(event.positionTime)
                let targetTime:CMTime = CMTimeMake(value: seconds, timescale: 1)
                Player.sharedInstance.player?.seek(to: targetTime)
            }
            return .success
        })
        
        commandCenter.playCommand.isEnabled = true
        commandCenter.playCommand.addTarget {event in
            Player.sharedInstance.player?.play()
            
            DispatchQueue.main.async {
                if let value:Float = Float(SpeedSelected.replacingOccurrences(of: "x", with: "")) {
                    Player.sharedInstance.player?.rate = value
                }
                
                App_Protocol.delegatePlayer?.UpdatePlayer()
                App_Protocol.delegatePlayerPopFuncs?.UpdatePlayer()
            }
            return .success
        }
        commandCenter.pauseCommand.isEnabled = true
        commandCenter.pauseCommand.addTarget {event in
            Player.sharedInstance.player?.pause()
            DispatchQueue.main.async {
                App_Protocol.delegatePlayer?.UpdatePlayer()
                App_Protocol.delegatePlayerPopFuncs?.UpdatePlayer()
            }
            return .success
        }
        
        commandCenter.nextTrackCommand.isEnabled = true
        commandCenter.nextTrackCommand.addTarget {event in
            self.TrackCommand(previous: false)
            return .success
        }
        commandCenter.previousTrackCommand.isEnabled = true
        commandCenter.previousTrackCommand.addTarget {event in
            self.TrackCommand()
            return .success
        }
    }
    
    
    
    
    func TrackCommand(previous:Bool = true) {
        
        if previous {
                App_Protocol.delegatePlayer?.Previous_Act()
        } else  {
                App_Protocol.delegatePlayer?.Next_Action()
        }
            
        
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()) {
            App_Protocol.delegatePlayerPopFuncs?.Refresh(AudioIndex: CurrentAudioIndes)
        }
        
//
//        switch UserDefaults.standard.string(forKey: "CurrentController") ?? "PlayerMainViewController" {
//            
//        case "MainPlayerViewController":
//                 
//             
//        default:
//             break
//        }
//        
        
        
//        currentWindow
            
//        switch UserDefaults.standard.string(forKey: "CurrentController") ?? "PlayerMainViewController" {
//            
//        case "PlayerMainViewController":
//                if previous {
//                    App_Protocol.delegatePlayer?.Previous_Act()
//                } else  {
//                    App_Protocol.delegatePlayer?.Next_Action()
//                }
//            break
//            
//        case "MainPlayerViewController":
//            
//            
//            if previous {
//                App_Protocol.delegatePlayerPopFuncs?.NextANDprevious_Action(Index: -1)
//            } else  {
//                App_Protocol.delegatePlayerPopFuncs?.NextANDprevious_Action(Index: 1)
//            }
//            
//            
////            switch UIApplication.shared.applicationState {
////                case .background, .inactive:
////                    if previous {
////                        App_Protocol.delegatePlayer?.Previous_Act()
////                    } else  {
////                       App_Protocol.delegatePlayer?.Next_Action()
////                }
////                case .active:
////                    if previous {
////                        App_Protocol.delegatePlayerPopFuncs?.NextANDprevious_Action(Index: -1)
////                    } else  {
////                        App_Protocol.delegatePlayerPopFuncs?.NextANDprevious_Action(Index: 1)
////                    }
////                default:
////                    break
////            }
//            
//            
//                
//            
//            break
//        default:
//            break
//        }
    }
    
    
    
    
    
    
}

extension PlayerBackground {
    
    public enum BufferStrategy {
        /// The player will wait until enough data is loaded to minimize stalling. This will take longer to laod in the beginning but will lead to a smoother playback. Sets `AVPlayer.automaticallyWaitsToMinimizeStalling` to `true`
        case minimizeStalling
        /// The player will play as soon as the buffer isn't empty. Sets `AVPlayer.automaticallyWaitsToMinimizeStalling` to `false`
        case playImmediately
    }
    
    
 
    
    
        
    
    
    
    ////////////////////////////////////////////////////////////////////////////////////////////////////Reset current track////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    
}
