//
//  PlayerView.swift
//  Music Player
//
//  Created by ajayprasanth on 22/01/24.
//

import UIKit
import AVFoundation

class MainPlayerView: UIView {
    
    @IBOutlet var PlayIcon: UIImageView!
//    @IBOutlet weak var PlayIconHeight: NSLayoutConstraint!
    
    @IBOutlet var PlayerSlider: UISlider!
    
    @IBOutlet var CurrentTime: UILabel!
    @IBOutlet var FavImg: UIImageView!
    @IBOutlet var Duration: UILabel!
    
    @IBOutlet var RepeatIcon: UIImageView!
    @IBOutlet var ShuffelIcon: UIImageView!
    
    @IBOutlet var SleepTimeImg: UIImageView!
    @IBOutlet var SpeedImg: UIImageView!
    @IBOutlet weak var PlayerMenu: UIStackView!
    
    var LoaderVu = Music_Player.Loader()
    
    var SourceVc: PlayerMainViewController!
    var PlayerSourceVu: MainPlayerViewController!
    
    var CurrentUrl:URL?

    var timer: Timer?
    var totalTime:Double = 100
    var AudioIndex:Int = 0
//    var AllFavSongs:[String] = []
    var DragStatus:Bool = false
    
//    var SongListInfo: [SongInfo] = []
    
    override func draw(_ rect: CGRect) {
        
        if Player.sharedInstance.player?.timeControlStatus == .playing {
            self.PlayIcon.image = UIImage(named: "MainPause")
        } else {
            self.PlayIcon.image = UIImage(named: "Mainplay")
        }
        
        self.PlayerMenu.layer.masksToBounds = true

        self.PlayIcon.layer.cornerRadius = self.PlayIcon.layer.frame.width/2
//        self.PlayIconHeight.constant = self.PlayIcon.layer.frame.width
        
        self.InitPlay()

        ImageTint.sharedInstance.imageTintcolorMethod(img: self.FavImg!, colorVu: PrimaryColor)
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayIcon!, colorVu: PrimaryColor)
        
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.SleepTimeImg!, colorVu: SleepSwitch ? PrimaryColor:UIColor.white)
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.SpeedImg!, colorVu: (SpeedSelected == "1.00x") ? UIColor.white:PrimaryColor)
        
        
        // ===== BUG 7 SE/iPad FIX: Add multiple event handlers for better compatibility =====
        // OLD: Only used .valueChanged with event tracking
        // NEW: Add both .valueChanged and touch events for reliable updates across devices
        PlayerSlider.addTarget(self, action: #selector(onSliderValChanged(slider:event:)), for: .valueChanged)
        PlayerSlider.addTarget(self, action: #selector(sliderTouchBegan(_:)), for: .touchDown)
        PlayerSlider.addTarget(self, action: #selector(sliderTouchEnded(_:)), for: [.touchUpInside, .touchUpOutside])
        
        DispatchQueue.main.async {
            self.RepeatIcon.image = UIImage(named: (UserDefaults.standard.string(forKey: "Repeat") ?? "Repeat"))
            self.ShuffelIcon.image = UIImage(named: ShuffelStatus)
        }
        
        // ===== BUG 7 ADDITIONAL FIX: Slider not working on SE and iPad =====
        // OLD BUGGY CODE - Slider minimumValue, isContinuous not set:
        // (No minimumValue initialization, defaulted differently on devices)
        // (No isContinuous setting, could cause update issues)
        //
        // NEW FIXED CODE - Initialize slider bounds and continuous mode:
        self.PlayerSlider.minimumValue = 0
        self.PlayerSlider.maximumValue = 100 // Default, will be updated in PlayerTimer
        self.PlayerSlider.isContinuous = true // Ensures smooth updates during drag
        
        self.PlayerSlider.minimumTrackTintColor = PrimaryColor.withAlphaComponent(0.6)
        self.PlayerSlider.thumbTintColor = PrimaryColor
                
        
    }
    
    
    func InitPlay() {
        DispatchQueue.main.async {
            if let MusicPlayer:AVPlayer = Player.sharedInstance.player {
                if let CurrentPlay = MusicPlayer.currentItem  {
                    self.PlayerSlider.value = Float((CurrentPlay.currentTime().seconds))
                    self.PlayerSlider.maximumValue = Float((CurrentPlay.duration.seconds))
                    self.startOtpTimer()
                    
                    self.CurrentUrl = Player.sharedInstance.urlOfCurrentlyPlayingInPlayer(player: MusicPlayer)
                                
                    self.AudioIndex = CurrentPlaylist.map({$0.SongURL}).firstIndex(of: Player.sharedInstance.playerCurrentUrl(player: MusicPlayer)!)!
                    
                    self.Check()
                } else {
                    self.PlayerSourceVu.view.makeToast("Sorry, something went wrong. Try again later", duration: 2.0, position: .center)
                }
            } else {
                self.PlayerSourceVu.view.makeToast("Sorry, something went wrong. Try again later", duration: 2.0, position: .center)
            }
        }
    }
    
    
    
    func startOtpTimer() {
        self.timer?.invalidate()
        self.timer = nil
        
        self.totalTime = (Player.sharedInstance.player?.currentItem?.duration.seconds)!-(Player.sharedInstance.player?.currentItem?.currentTime().seconds)!
          DispatchQueue.main.async {
              self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.updateTimer), userInfo: nil, repeats: true)
              self.PlayerTimer()
          }
       }

    
    
    @objc func updateTimer() {
           if totalTime >= 0 {
               totalTime -= 1
               self.PlayerTimer()
           } else {
               if let timer = self.timer {
                   self.timer?.invalidate()
                   self.timer = nil
               }
           }
       }
    
    
    
    func stopPlayer() {
        
        self.PlayerSlider.value = 1.0
        self.CurrentTime.text = "00:00"
        self.PlayIcon.image = UIImage(named: "Mainplay")
        self.timer?.invalidate()
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayIcon!, colorVu: PrimaryColor)
    }
    
    
    
    func PlayerTimer() {
        if let player:AVPlayerItem = Player.sharedInstance.player?.currentItem {
            if let playerDuration:Double = Player.sharedInstance.player?.currentItem!.duration.seconds {
                
                guard !(playerDuration.isNaN || playerDuration.isInfinite) else {
                    return
                }
                
                // ===== BUG 7 FIX: MainPlayerViewController slider not working correctly =====
                // OLD BUGGY CODE - Slider maximum value was never set:
                // (No maximumValue was being set, so slider defaulted to 1.0)
                //
                // NEW FIXED CODE - Set slider maximum to match song duration:
                self.PlayerSlider.maximumValue = Float(playerDuration)
                
                let (h,m,s) = secondsToHoursMinutesSeconds(Int((player.currentTime().seconds)))
                let (Dh,Dm,Ds) = self.secondsToHoursMinutesSeconds(Int((playerDuration)))
                
                if !DragStatus {
                    self.PlayerSlider.value = Float((player.currentTime().seconds))
                }
                self.CurrentTime.text = String(format: "%02i:%02i",m,s+1)
                self.Duration.text = String(format: "%02i:%02i",Dm,Ds)
                
//                print("self.Duration.text :",self.Duration.text)
                
//                PlayerBackground.sharedInstance.setupNowPlaying(SongDetail:CurrentPlaylist[self.AudioIndex])
                
            }
        }
    }
    
    func StopAndReset() {
        self.timer?.invalidate()
        self.timer = nil
        self.CurrentTime.text = "00:00"
    }
    
    
    func secondsToHoursMinutesSeconds(_ seconds: Int) -> (Int, Int, Int) {
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    
    
    
    // ===== BUG 7 SE/iPad FIX: Simplified slider handlers =====
    @objc func sliderTouchBegan(_ slider: UISlider) {
        self.DragStatus = true
    }
    
    @objc func sliderTouchEnded(_ slider: UISlider) {
        let seconds : Int64 = Int64(PlayerSlider.value)
        let targetTime:CMTime = CMTimeMake(value: seconds, timescale: 1)
        Player.sharedInstance.player?.seek(to: targetTime)
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.5) {
            if let duration = Player.sharedInstance.player?.currentItem?.duration.seconds,
               let current = Player.sharedInstance.player?.currentItem?.currentTime().seconds {
                self.totalTime = duration - current
            }
            self.DragStatus = false
        }
    }
    
    @objc func onSliderValChanged(slider: UISlider, event: UIEvent) {
        // OLD BUGGY CODE - Touch phase detection unreliable on SE/iPad:
        // if let touchEvent = event.allTouches?.first {
        //     self.DragStatus = true
        //     switch touchEvent.phase {
        //     case .began:
        //         break
        //     case .moved:
        //         let (Dh,Dm,Ds) = self.secondsToHoursMinutesSeconds(Int((slider.value)))
        //         self.CurrentTime.text = String(format: "%02i:%02i",Dm,Ds)
        //         break
        //     case .ended:
        //         let seconds : Int64 = Int64(PlayerSlider.value)
        //         let targetTime:CMTime = CMTimeMake(value: seconds, timescale: 1)
        //         Player.sharedInstance.player?.seek(to: targetTime)
        //         DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.5) {
        //             self.totalTime = (Player.sharedInstance.player?.currentItem?.duration.seconds)!-(Player.sharedInstance.player?.currentItem?.currentTime().seconds)!
        //             self.DragStatus = false
        //         }
        //         break
        //     default:
        //         break
        //     }
        // }
        //
        // NEW FIXED CODE - Update time display continuously during drag:
        if self.DragStatus {
            let (Dh,Dm,Ds) = self.secondsToHoursMinutesSeconds(Int((slider.value)))
            self.CurrentTime.text = String(format: "%02i:%02i",Dm,Ds)
        }
    }
    

}

// MARK: -   Button Action

extension MainPlayerView {
     

    
    @IBAction func Backward_Action(_ sender: Any) {
        let seconds : Int64 = Int64(PlayerSlider.value-10)
        let targetTime:CMTime = CMTimeMake(value: seconds, timescale: 1)
        Player.sharedInstance.player?.seek(to: targetTime)
    }
    
    @IBAction func Shuffle_Action(_ sender: Any) {
        Player.sharedInstance.player?.pause()
        if self.ShuffelIcon.image == UIImage(named: ShuffelStatus) {
            UnShuffeldPlaylist = CurrentPlaylist
            CurrentPlaylist = CurrentPlaylist.shuffled()
            ShuffelStatus = "shuffle"
        } else {
            CurrentPlaylist = UnShuffeldPlaylist
            ShuffelStatus = "shuffleDisable"
        }
        
        self.ShuffelIcon.image = UIImage(named: ShuffelStatus)
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.5) {
            self.FuncFromStart()
        }
    }
     
    
    @IBAction func Previous_Action(_ sender: Any) {
        self.NextPreviusFunc(Index: (AudioIndex == 0 ? 0:-1))
        self.Click_Func()
    }
    
    @IBAction func Play_Action(_ sender: Any) {
        if Player.sharedInstance.player?.timeControlStatus == .playing {
//        if self.PlayIcon.image == UIImage(named: "MainPause") {
            Player.sharedInstance.player?.pause()
            self.SourceVc.PlayerVu.PlayIcon.image = UIImage(named: "play")
            self.PlayIcon.image = UIImage(named: "Mainplay")
            
            self.timer?.invalidate()
            self.timer = nil
            
        } else if CurrentTime.text! == "00:00" {
            Player.sharedInstance.InitPlay(SongDetail: CurrentPlaylist[self.AudioIndex])
            App_Protocol.delegateHomeFuncs?.reloadTable()
            self.SourceVc.PlayerVu.PlayIcon.image = UIImage(named: "pause")
            self.PlayIcon.image = UIImage(named: "MainPause")
            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1.0) {
                self.InitPlay()
            }
        } else {
            self.SourceVc.PlayerVu.PlayIcon.image = UIImage(named: "pause")
            Player.sharedInstance.player?.play()
            self.PlayIcon.image = UIImage(named: "MainPause")
            DispatchQueue.main.async {
                if let value:Float = Float(SpeedSelected.replacingOccurrences(of: "x", with: "")) {
                    Player.sharedInstance.player?.rate = value
                }
                
                self.startOtpTimer()
            }
        }
        
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.SourceVc.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayIcon!, colorVu: PrimaryColor)
        self.Click_Func()
    }
    
    
    
    @IBAction func Next_Action(_ sender: Any) {
        
        self.NextPreviusFunc(Index: 1)
        self.Click_Func()
    }
    
    func Click_Func() {
        if PaymentHistory.sharedInstance.paymentInfo() {
            AudioClickBasis.shared.Click_Monitor()
        } else {
            UserDefaults.standard.setValue(0, forKey: "AudioClickCount")
        }
    }
    
    @IBAction func Repeat_Action(_ sender: Any) {
        
        switch UserDefaults.standard.string(forKey: "Repeat") ?? "Repeat" {
        case "Repeat":
            UserDefaults.standard.setValue("RepeatOnce", forKey: "Repeat")
        case "RepeatOnce":
            UserDefaults.standard.setValue("repeatDisable", forKey: "Repeat")
        case "repeatDisable":
            UserDefaults.standard.setValue("Repeat", forKey: "Repeat")
        default:
            break
        }
        
        DispatchQueue.main.async {
            self.RepeatIcon.image = UIImage(named: (UserDefaults.standard.string(forKey: "Repeat") ?? "Repeat"))
        }
        self.Click_Func()
    }
    
    @IBAction func Forward_Action(_ sender: Any) {
        let seconds : Int64 = Int64(PlayerSlider.value+10)
        let targetTime:CMTime = CMTimeMake(value: seconds, timescale: 1)
        Player.sharedInstance.player?.seek(to: targetTime)
        self.Click_Func()
    }
    
    
    
    @IBAction func Fav_Action(_ sender: Any) {
        
        var Path:String = "" /*CurrentPlaylist[self.AudioIndex].SongURL.path.components(separatedBy: "/Documents").count == 2 ?  CurrentPlaylist[self.AudioIndex].SongURL.path.components(separatedBy: "/Documents")[1]:CurrentPlaylist[self.AudioIndex].SongURL.description.components(separatedBy: "id=")[1]*/
        
        if self.PlayerSourceVu.AudioFileUrl == nil {
            if CurrentPlaylist[self.AudioIndex].SongURL.path.contains("/Documents") {
                Path = CurrentPlaylist[self.AudioIndex].SongURL.path.components(separatedBy: "/Documents")[1]
            } else {
                Path = CurrentPlaylist[self.AudioIndex].SongURL.valueOf("id")!
            }
        } else {
            if self.PlayerSourceVu.AudioFileUrl.path.contains("/Documents") {
                Path = self.PlayerSourceVu.AudioFileUrl.path.components(separatedBy: "/Documents")[1]
            } else {
                Path = self.PlayerSourceVu.AudioFileUrl.valueOf("id")!
            }
        }
        
        
            
        
        if self.CheckStatus() {
            DispatchQueue.main.async {
                self.PlayerSourceVu.view.makeToast("Favourite removed successfully", duration: 2.0, position: .center)
            }
            CoreDataModel.sharedInstance.deleteFavItem(entity: CDFavorite, songUrl: Path)
        } else {
            DispatchQueue.main.async {
                self.PlayerSourceVu.view.makeToast("Favourite added successfully", duration: 2.0, position: .center)
            }
            CoreDataModel.sharedInstance.InsertFavSongs(CDFavorite, songUrl: Path)
        }
         
        DispatchQueue.main.async {
            self.PlayerSourceVu.Favorite = CoreDataModel.sharedInstance.FavSongList(entity: CDFavorite)
            self.Check()
            App_Protocol.delegateHomeFuncs?.RefreshFavs()
            App_Protocol.delegateHomeFuncs?.search_Call()
        }
        
    }
    
    
    @IBAction func Playlist_Action(_ sender: Any) {
        Xib_Support().AddPlayListXIBPreView(MainVu: self.PlayerSourceVu, Path: "\(CurrentPlaylist[self.AudioIndex].SongURL.path.components(separatedBy: "/Documents").count == 2 ?  CurrentPlaylist[self.AudioIndex].SongURL.path.components(separatedBy: "/Documents")[1]:CurrentPlaylist[self.AudioIndex].SongURL.description.components(separatedBy: "id=")[1])")
    }
    
    @IBAction func OffTimer_Action(_ sender: Any) {
        Xib_Support().SleepTimerXIBPreView(MainVu: self.PlayerSourceVu)
    }
    
    @IBAction func Speed_Action(_ sender: Any) {
        Xib_Support().SpeedXIBPreView(MainVu: self.PlayerSourceVu)
    }
    
    
    
    @IBAction func Share_Action(_ sender: Any) {
        
        
        var sharedURL:URL!
        self.LoaderVu.Load(sourceL: self.PlayerSourceVu, lodertxt: "File loading")
        
        
        if self.PlayerSourceVu.AudioFileUrl == nil {
            sharedURL = Player.sharedInstance.urlOfCurrentlyPlayingInPlayer(player: Player.sharedInstance.player!)!
        } else {
            sharedURL = self.PlayerSourceVu.AudioFileUrl
        }
        
        
        if sharedURL.path.contains("/Documents") {
            DispatchQueue.main.async {
                self.sharedTxt(Url:sharedURL)
                self.LoaderVu.close()
            }
        } else {
            FileManager.default.clearTmpDirectory()
            GetSongFromLibraty.shared.export(SongInfo: CurrentPlaylist[self.AudioIndex]) { fileURL, error in
                guard let fileURL = fileURL, error == nil else {
                    self.LoaderVu.close()
                    return
                }
                DispatchQueue.main.async {
                    self.sharedTxt(Url:fileURL)
                    self.LoaderVu.close()
                }
            }
        }
        
    }
    
    
     
    
    
    
    func NextPreviusFunc(Index:Int) {
        self.AudioIndex = CurrentPlaylist.map({$0.SongURL}).firstIndex(of: Player.sharedInstance.playerCurrentUrl(player: Player.sharedInstance.player!)!)!
        
        if  (Index == -1 && AudioIndex < CurrentPlaylist.count) || (Index == 1 && AudioIndex < CurrentPlaylist.count-1)  {
//            Player.sharedInstance.player?.pause()
            self.AudioIndex = AudioIndex+Index
            DispatchQueue.main.async {
                self.CurrentUrl = CurrentPlaylist[self.AudioIndex].SongURL
                
                if Player.sharedInstance.player?.timeControlStatus == .playing {

                  self.resetPlayer()
               Player.sharedInstance.player?.pause()
                    DispatchQueue.main.async {
                        Player.sharedInstance.InitPlay(SongDetail: CurrentPlaylist[self.AudioIndex])
                        App_Protocol.delegateHomeFuncs?.reloadTable()
                    }
                }
                
                else {
                    self.PlayIcon.image = UIImage(named: "Mainplay")
                    Player.sharedInstance.NextPreviousInitPlay(SongDetail: CurrentPlaylist[self.AudioIndex])
                    self.StopAndReset()
                }
                self.PlayerSourceVu.Refresh(AudioIndex: self.AudioIndex)
                ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayIcon!, colorVu: PrimaryColor)
            }
        } else {
            if UserDefaults.standard.string(forKey: "Repeat") ?? "Repeat" == "Repeat" && Index == 1 {
                self.FuncFromStart()
            } else if self.PlayIcon.image == UIImage(named: "Mainplay") {
                self.stopPlayer()
            } else {
                
            }
        }
    }
    

    
    
    func FuncFromStart() {
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()) {
            Player.sharedInstance.InitPlay(SongDetail: CurrentPlaylist[0])
            App_Protocol.delegateHomeFuncs?.reloadTable()
            self.PlayerSourceVu.Refresh(AudioIndex: 0)
            self.AudioIndex = 0
            self.resetPlayer()
        }
    }
    
    
    func CurrentPlayedSong(AudioIntex:Int) {
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()) {
            self.PlayIcon.image = UIImage(named: "MainPause")
            Player.sharedInstance.InitPlay(SongDetail: CurrentPlaylist[AudioIntex])
            App_Protocol.delegateHomeFuncs?.reloadTable()
            self.PlayerSourceVu.Refresh(AudioIndex: AudioIntex)
            self.AudioIndex = AudioIntex
            self.resetPlayer()
            ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayIcon!, colorVu: PrimaryColor)
        }
    }
    
    
    func sharedTxt(Url:URL) {
        let shareTxt = "Play more songs @ \(APP_LINK)"
        let activityViewController = UIActivityViewController(activityItems: [Url, shareTxt], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.PlayerSourceVu.view // so that iPads won't crash
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop, UIActivity.ActivityType.postToFacebook ]
        
        activityViewController.popoverPresentationController?.sourceRect = self.PlayerSourceVu.view.bounds
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: self.PlayerSourceVu.view.bounds.midX, y: self.PlayerSourceVu.view.bounds.maxY, width: 0, height: 0)
        
        self.PlayerSourceVu.present(activityViewController, animated: true, completion: nil)
        activityViewController.completionWithItemsHandler = { activity, success, items, error in
            FileManager.default.clearTmpDirectory()
        }
    }
    
    
    
    
    func resetPlayer() {
        self.Check()
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1.0) {
            if let playerDuration:Double = Player.sharedInstance.player?.currentItem!.duration.seconds {
                
                guard !(playerDuration.isNaN || playerDuration.isInfinite) else {
                    return
                }
                
                self.PlayerSlider.value = 1.0
                self.PlayerSlider.maximumValue = Float((Player.sharedInstance.player?.currentItem?.duration.seconds)!)
                self.startOtpTimer()
                
                App_Protocol.delegatePlayer?.PlaySelectedUpdate(index: self.AudioIndex)
            }
        }
    }
    
    
    
    
    
    func Check() {
        DispatchQueue.main.async {
            if self.PlayerSourceVu.Favorite.contains("\(self.CurrentUrl!.path.components(separatedBy: "/Documents").count == 2 ?  self.CurrentUrl!.path.components(separatedBy: "/Documents")[1]:self.CurrentUrl!.description.components(separatedBy: "id=")[1])") {
                self.FavImg.image = UIImage(named: "Red heart")
            } else {
                self.FavImg.image = UIImage(named: "heart")
            }
            ImageTint.sharedInstance.imageTintcolorMethod(img: self.FavImg!, colorVu: PrimaryColor)
        }
    }

    
    
    func CheckStatus() -> Bool {
        if self.PlayerSourceVu.Favorite.contains("\(self.CurrentUrl!.path.components(separatedBy: "/Documents").count == 2 ?  self.CurrentUrl!.path.components(separatedBy: "/Documents")[1]:self.CurrentUrl!.description.components(separatedBy: "id=")[1])") {
            self.FavImg.image = UIImage(named: "Red heart")
            ImageTint.sharedInstance.imageTintcolorMethod(img: self.FavImg!, colorVu: PrimaryColor)
            return true
        } else {
            self.FavImg.image = UIImage(named: "heart")
            ImageTint.sharedInstance.imageTintcolorMethod(img: self.FavImg!, colorVu: PrimaryColor)
            return false
        }
    }
    
    
    
    
}




class CustomNewSlider: UISlider {
  @IBInspectable var trackHeight: CGFloat = 10

  override func trackRect(forBounds bounds: CGRect) -> CGRect {
      let recs:CGRect = CGRect(origin: CGPoint(x: bounds.origin.x, y: bounds.origin.y+10), size: bounds.size)
      
      return CGRect(origin: recs.origin, size: CGSize(width: bounds.width, height: trackHeight))
  }
}


