//
//  Playerview.swift
//  Music Player
//
//  Created by ajayprasanth on 04/11/23.
//

import UIKit

class Playerview: UIView {
    @IBOutlet weak var PlayIcon: UIImageView!
    @IBOutlet weak var SongName: UILabel!
    @IBOutlet weak var SongSubLbl: UILabel!
    @IBOutlet weak var PlayerScale: NSLayoutConstraint!
    
    
    var timer: Timer?
    var totalTime:Double = 100
    var widthCalc:Double = 0
    var AudioIndex: Int = 0
    
    var CurrentPlayItem:SongInfo?
    
    var Source = PlayerMainViewController()
    
    
    @IBAction func Play_Action(_ sender: Any) {
        
        if Player.sharedInstance.PlayerStoped {
            Player.sharedInstance.InitPlay(SongDetail: CurrentPlaylist[self.AudioIndex])
            self.Source.viewDragImage.image = CurrentPlaylist[self.AudioIndex].artwork
            self.PlayIcon.image = UIImage(named: "pause")
            self.startOtpTimer()
        } else {
            if Player.sharedInstance.player?.timeControlStatus == .playing {
                
//            if self.PlayIcon.image == UIImage(named: "pause") {
                Player.sharedInstance.player?.pause()
                self.PlayIcon.image = UIImage(named: "play")
            } else { 
                Player.sharedInstance.player?.play()
                self.PlayIcon.image = UIImage(named: "pause")
                self.startOtpTimer()
                DispatchQueue.main.async {
                    if let value:Float = Float(SpeedSelected.replacingOccurrences(of: "x", with: "")) {
                        Player.sharedInstance.player?.rate = value
                    }
                }
            }
        }
        App_Protocol.delegateHomeFuncs?.reloadTable()
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayIcon!, colorVu: PrimaryColor)
    }
    
    

    @IBAction func MainPlayer_Action(_ sender: Any) {
        
        
        if CurrentPlaylist.count == 0 {
            if let  PlayerUrl = Player.sharedInstance.playerCurrentUrl(player: Player.sharedInstance.player!) {
                CurrentPlaylist.append(Player.sharedInstance.playinfo(Url: PlayerUrl))
                DispatchQueue.main.async {
                    self.AudioIndex = 0
                }
            } else {
                return
            }
        } else {
            guard let audionum =  CurrentPlaylist.map({$0.SongURL}).firstIndex(of: Player.sharedInstance.playerCurrentUrl(player: Player.sharedInstance.player!)!) else {
                return
            }
            self.AudioIndex = audionum
        }
        
                
//        self.AudioIndex = CurrentPlaylist.map({$0.SongURL}).firstIndex(of: Player.sharedInstance.playerCurrentUrl(player: Player.sharedInstance.player!)!)!
        
        DispatchQueue.main.async {
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "MainPlayerViewController") as! MainPlayerViewController
            vc.getAudioImage = CurrentPlaylist[self.AudioIndex].artwork
            vc.getAudioFileName = CurrentPlaylist[self.AudioIndex].AudioTitle
            vc.SourceVc = self.Source
            
            vc.modalPresentationStyle = .fullScreen
            self.Source.present(vc, animated: true)
        }
    }
    
    
    func startOtpTimer() {
        self.timer?.invalidate()
        self.timer = nil
          DispatchQueue.main.async {
              self.totalTime = (Player.sharedInstance.player?.currentItem?.duration.seconds)!
              if Player.sharedInstance.player!.isPlaying && self.totalTime.isNaN {
                  self.startOtpTimer()
              }
              if self.totalTime > 0 {
                  self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.updateTimer), userInfo: nil, repeats: true)
              }
          }
       }
    

 
    
    
    
    @objc func updateTimer() {
        
           if totalTime != 0 {
               totalTime -= 1
               
               if let playerDuration:Double = Player.sharedInstance.player?.currentItem!.duration.seconds {
                   guard !(playerDuration.isNaN || playerDuration.isInfinite) else {
                       return
                   }
                   if self.totalTime.isNaN {
                       self.totalTime = (Player.sharedInstance.player?.currentItem?.duration.seconds)!-1
                   }
                   
                   self.PlayerScale.constant = CGFloat(UIScreen.main.bounds.width-(UIScreen.main.bounds.width/playerDuration)*(Player.sharedInstance.player?.currentItem?.currentTime().seconds)!)
                   
//                   PlayerBackground.sharedInstance.setupNowPlaying(SongDetail:CurrentPlaylist[self.AudioIndex])
               }
           } else {
               DispatchQueue.main.async {
                   if self.timer != nil {
                       self.timer?.invalidate()
                       self.timer = nil
                       self.PlayerScale.constant = UIScreen.main.bounds.width
                   }
               }
           }
       }
    
    
    
    
    @IBAction func Next_Action(_ sender: Any) {
        self.NextRun_Action()
    }
    
    
    func NextRun_Action() {
        
//        if let player = Player.sharedInstance.player {
//            if let PlayerUrl = Player.sharedInstance.playerCurrentUrl(player: player) {
//                if CurrentPlaylist.count > 0 {
//                    self.AudioIndex = CurrentPlaylist.map({$0.SongURL}).firstIndex(of: PlayerUrl)!
//                }
//            }
//        }
        
        
        
        if CurrentPlaylist.count > 0 {
            if Player.sharedInstance.player?.timeControlStatus == .playing {
                self.AudioIndex = CurrentPlaylist.map({$0.SongURL}).firstIndex(of: Player.sharedInstance.playerCurrentUrl(player: Player.sharedInstance.player!)!)!
                
                if  AudioIndex < CurrentPlaylist.count-1 {
                    Player.sharedInstance.player?.pause()
                    self.AudioIndex = self.AudioIndex+1
                    self.SongName.text = CurrentPlaylist[self.AudioIndex].AudioTitle
                    self.SongSubLbl.text = "\(CurrentPlaylist[self.AudioIndex].Duration)  \(CurrentPlaylist[self.AudioIndex].Contributor)"
                    
                    if ((Player.sharedInstance.player?.isPlaying) != nil) {
                        self.PlayIcon.image = UIImage(named: "pause")
                        DispatchQueue.main.async {
                            Player.sharedInstance.InitPlay(SongDetail: CurrentPlaylist[self.AudioIndex])
                            App_Protocol.delegateHomeFuncs?.reloadTable()
                            self.Source.viewDragImage.image = CurrentPlaylist[self.AudioIndex].artwork
                        }
                    } else {
                        self.PlayIcon.image = UIImage(named: "play")
                        Player.sharedInstance.PlayerStoped = true
                        self.Source.PlaySelectedUpdate(index: self.AudioIndex)
                    }
                    
                } else {
                    
                    if UserDefaults.standard.string(forKey: "Repeat") ?? "Repeat" == "Repeat" && AudioIndex == CurrentPlaylist.count-1 {
                        self.AudioIndex = 0
                        self.FuncFromStart(AudioIndex: self.AudioIndex)
                    } else {
                        self.stopPlayer()
                    }
                }
            }
        }
        CurrentAudioIndes = self.AudioIndex
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayIcon!, colorVu: PrimaryColor)
        
    }
    
    
    
    
    func stopPlayer() {
        DispatchQueue.main.async {
            if Player.sharedInstance.player?.timeControlStatus == .paused {
//            if self.PlayIcon.image == UIImage(named: "play") {
                self.PlayerScale.constant = UIScreen.main.bounds.width
                self.timer?.invalidate()
            }
        }
        
        self.SongName.text = CurrentPlaylist[self.AudioIndex].AudioTitle
        self.SongSubLbl.text = "\(CurrentPlaylist[self.AudioIndex].Duration)  \(CurrentPlaylist[self.AudioIndex].Contributor)"
    }
    
    
    
    func FuncFromStart(AudioIndex:Int) {
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()) {
            if Player.sharedInstance.player?.timeControlStatus == .playing {
//            if self.PlayIcon.image == UIImage(named: "pause") {
                Player.sharedInstance.InitPlay(SongDetail: CurrentPlaylist[AudioIndex])
                App_Protocol.delegateHomeFuncs?.reloadTable()
                self.Source.viewDragImage.image = CurrentPlaylist[self.AudioIndex].artwork
            } else {
                Player.sharedInstance.NextPreviousInitPlay(SongDetail: CurrentPlaylist[AudioIndex])
                self.Source.viewDragImage.image = CurrentPlaylist[self.AudioIndex].artwork
            }
            self.SongName.text = CurrentPlaylist[AudioIndex].AudioTitle
            self.SongSubLbl.text = "\(CurrentPlaylist[AudioIndex].Duration)  \(CurrentPlaylist[AudioIndex].Contributor)"
        }
    }

    
    
    
    @IBAction func Stop_Action(_ sender: Any) {
        self.Source.minimisePlayerAndReset()
        DispatchQueue.main.async {
            App_Protocol.delegateHomeFuncs?.reloadTable()
        }
    }
    
    
    
    
    @IBAction func Previous_Action(_ sender: Any) {
        self.PreviousRun_Act()
    }
    
    

    func PreviousRun_Act() {
        
        if CurrentPlaylist.count > 0 {
            if Player.sharedInstance.player?.timeControlStatus == .playing {
                self.AudioIndex = CurrentPlaylist.map({$0.SongURL}).firstIndex(of: Player.sharedInstance.playerCurrentUrl(player: Player.sharedInstance.player!)!)!
                
                if AudioIndex >= 1  {
                    self.AudioIndex = self.AudioIndex-1
                    self.SongName.text = CurrentPlaylist[self.AudioIndex].AudioTitle
                    self.SongSubLbl.text = "\(CurrentPlaylist[self.AudioIndex].Duration)  \(CurrentPlaylist[self.AudioIndex].Contributor)"
                    
                    if Player.sharedInstance.player?.timeControlStatus == .playing {

                        Player.sharedInstance.player?.pause()
                        DispatchQueue.main.async {
                            Player.sharedInstance.InitPlay(SongDetail: CurrentPlaylist[self.AudioIndex])
                            App_Protocol.delegateHomeFuncs?.reloadTable()
                            self.Source.viewDragImage.image = CurrentPlaylist[self.AudioIndex].artwork
                        }
                    } else {
                        Player.sharedInstance.PlayerStoped = true
                        self.Source.PlaySelectedUpdate(index: self.AudioIndex)
                    }
                }
            }
        }
        CurrentAudioIndes = self.AudioIndex
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayIcon!, colorVu: PrimaryColor)
        
    }
    
    
    
    
}
