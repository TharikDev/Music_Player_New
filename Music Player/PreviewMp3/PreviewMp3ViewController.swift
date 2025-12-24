//
//  PreviewMp3ViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 10/12/24.
//

import UIKit
import AVFoundation

class PreviewMp3ViewController: UIViewController {

    @IBOutlet weak var Share:UILabel!
    @IBOutlet weak var Edit:UILabel!
    @IBOutlet weak var Close:UILabel!
    @IBOutlet weak var PlayImg: UIImageView!
    @IBOutlet weak var SongBGImg: UIImageView!
    @IBOutlet weak var PlayBg: UILabel!
    @IBOutlet weak var AdVu:UIView!
    @IBOutlet weak var Filename:UILabel!
    @IBOutlet weak var PlayerSlider:UISlider!
    @IBOutlet weak var CurrentTime:UILabel!
    @IBOutlet weak var Duration:UILabel!
    
    
//    @IBOutlet weak var Diskload:UIView!
//    @IBOutlet weak var Disktxt:UILabel!

    
    
    var LoaderVu = Music_Player.Loader()
    var player:AVPlayer?
    var musicURL = Bundle.main.url(forResource: "Badass", withExtension: "mp3")
    var fileName = ""
    var timer: Timer?
    var Playertimer: Timer?
    var totalLineTime:Double = 0.0
    var timePeriod: Double = 0.0
    var totalTime:Int = 0
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.Share.RoundLbl()
        self.Edit.RoundLbl()
        self.Close.RoundLbl()
        self.PlayBg.RoundLbl()
         
        let AudioInfo = Player.sharedInstance.playinfo(Url: musicURL!)
        
        self.SetSongInfo(AudioInfo: AudioInfo)
        self.playPlayer()
        
        self.PlayerSlider.addTarget(self, action: #selector(onSliderValChanged(slider:event:)), for: .valueChanged)
    }
    
    
    
    
    
    override func viewDidAppear(_ animated: Bool) {
        
        if PaymentHistory.sharedInstance.paymentInfoVerify() {
            self.AdVu.isHidden = false
//            self.Diskload.isHidden = true
            Xib_Support().TestAdView_PopupXIBVu(MainVu: self.AdVu, SourceVc: self)
        } else {
            self.AdVu.isHidden = true
//            self.Diskload.isHidden = false
        }
        
        
        UserDefaults.standard.setValue("1", forKey: "AppOpenFirst")
        let playerItem = AVPlayerItem(url: musicURL!)
        self.player = AVPlayer(playerItem: playerItem)
        self.PlayImg.image = UIImage(named: "PlayCut")
    }
    
    
    
    
    func SetSongInfo(AudioInfo: SongInfo) {
        self.Filename.text = AudioInfo.AudioTitle
        self.Duration.text = AudioInfo.Duration
        self.SongBGImg.image = AudioInfo.artwork
        self.CurrentTime.text = "00:00"
        self.musicURL = AudioInfo.SongURL
    }
    
    
    
    @IBAction func Back(_ sender: Any) {
        DispatchQueue.main.asyncAfter(deadline: .now(), execute: {
            FileManager.default.clearTmpDirectory()
        })
        navigationController?.popViewController(animated: true)
    }
    

    
    
    @IBAction func Play_Action(_ sender: UIButton) {
        
        if self.PlayImg.image == UIImage(named: "PauseCut") {
            self.player?.pause()
            self.PlayImg.image = UIImage(named: "PlayCut")
            self.Playertimer?.invalidate()
            self.Playertimer = nil
        } else {
            self.PlayImg.image = UIImage(named: "PauseCut")
            self.player!.play()
            Playertimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.SliderTime), userInfo: nil, repeats: true)
        }
    }
    
    
    
    
    @objc func SliderTime() {
        if self.totalTime >= 0 {
            self.totalTime -= 1
            self.totalLineTime += 1
            self.PlayerTimer()
        } else {
            if let timer = self.Playertimer {
                self.Playertimer?.invalidate()
                self.Playertimer = nil
                self.totalLineTime = 0
                self.ResetTime()
            }
        }
    }
    
    
    
    
//    PauseCut
    
    func ResetTime() {
        self.Playertimer?.invalidate()
        self.Playertimer = nil
        self.timer?.invalidate()
        self.timer = nil
        self.totalLineTime = 0
        self.PlayImg.image = UIImage(named: "PlayCut")
        self.CurrentTime.text = "00:00"
        self.PlayerSlider.value = 0.0
        self.totalTime = Int(self.PlayerSlider.maximumValue)+1
        self.player?.stop()
    }

    
    
    func playPlayer() {
        let playerItem = AVPlayerItem(url: musicURL!)
        self.player = AVPlayer(playerItem: playerItem)
        self.PlayImg.image = UIImage(named: "PlayCut")
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1.0) {
            if let playerDuration:Double = self.player?.currentItem!.duration.seconds {
                self.PlayerSlider.minimumValue = 0.0
                self.PlayerSlider.maximumValue = Float(playerDuration)
                self.PlayerSlider.value = 0.0
                let durationInit = Int(playerDuration)
                if self.PlayerSlider.maximumValue > Float(durationInit) {
                    self.totalTime = Int(self.PlayerSlider.maximumValue)+1
                } else {
                    self.totalTime = Int(self.PlayerSlider.maximumValue)
                }
            }
        }
    }
    
    
    
    
    
    func PlayerTimer() {
        if let player:AVPlayerItem = self.player?.currentItem {
            if let playerDuration:Double = self.player?.currentItem!.duration.seconds {
                guard !(playerDuration.isNaN || playerDuration.isInfinite) else {
                    return
                }
                
                let (h,m,s) = secondsToHoursMinutesSeconds(Int((player.currentTime().seconds)))
                let (Dh,Dm,Ds) = self.secondsToHoursMinutesSeconds(Int((playerDuration)))
                                
                self.PlayerSlider.value = Float((player.currentTime().seconds))
                self.CurrentTime.text = String(format: "%02i:%02i",m,s)
                self.Duration.text = String(format: "%02i:%02i",Dm,Ds)
            }
        }
    }
    
    

    
    func secondsToHoursMinutesSeconds(_ seconds: Int) -> (Int, Int, Int) {
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    
    
}



extension PreviewMp3ViewController {
    
    
    @IBAction func Next_Action(_ sender: UIButton) {
        let targetTime:CMTime = CMTimeMake(value: Int64(self.PlayerSlider.value)+10, timescale: 1)
        self.player?.seek(to: targetTime)
            
    }
    
    
    @IBAction func Previous_Action(_ sender: UIButton) {
        let targetTime:CMTime = CMTimeMake(value: Int64(self.PlayerSlider.value)-10, timescale: 1)
        self.player?.seek(to: targetTime)
    }
    
        
    @IBAction func Share_Action(_ sender: UIButton) {
        if self.player?.timeControlStatus == .playing {
            self.player?.stop()
            self.playPlayer()
        }
        self.sharedImage(sharedUrl: self.musicURL!)
    }
    
    
    @IBAction func Rename_Action(_ sender: UIButton) {
        Xib_Support().Rename_VuXIBFunc(sourceVu: self)
    }
    

    
    
    @IBAction func Save_Action(_ sender: UIButton) {
        
        
        let alert = UIAlertController(title: "Do you want to save this trimmed audio?", message: nil, preferredStyle: UIAlertController.Style.alert)

        alert.addAction(UIAlertAction(title: "No", style: UIAlertAction.Style.destructive, handler: {_ in
            
        }))

        alert.addAction(UIAlertAction(title: "Yes", style: UIAlertAction.Style.default, handler: {_ in
            
            self.SaveSongs(fileNameStr:self.fileName)
            
        }))

        self.present(alert, animated: true, completion: nil)
    }
    
    

    func SaveSongs(fileNameStr:String) {
        
        if let currentFileURL = self.musicURL {
            let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let newFileURL = documentsDirectory.appendingPathComponent("MP3Cutter/\(fileNameStr).m4r")

            
            do {
                try FileManager.default.moveItem(at: currentFileURL, to: newFileURL)
                DispatchQueue.main.async {
                    let fileURL = Player.sharedInstance.playinfo(Url: newFileURL)
                    self.SetSongInfo(AudioInfo: fileURL)
                }
            } catch {
                print("Error renaming file: \(error.localizedDescription)")
            }
        }
            
    UIApplication.shared.keyWindow?.rootViewController!.view.makeToast("Your cut song is saved in Mp3 Clips", duration: 2.0, position: .center)
        GetAllmp3CutSongs.GetAll()
        
        // ===== BUG 6 FIX: MP3 Cutter offline - don't show ad loader =====
        // OLD BUGGY CODE - Always showed ad loader even offline:
        // if PaymentHistory.sharedInstance.paymentInfoVerify() {
        //     DispatchQueue.main.asyncAfter(deadline: .now()+0.5, execute: {
        //         App_Protocol.delegateHomeFuncs?.Mp3List(Intex: 4)
        //         loaderProgress.shared.callVu(SourceVu: (UIApplication.shared.keyWindow?.rootViewController)!,adtype: "Reward_Interstitial_AD")
        //     })
        // }
        //
        // NEW FIXED CODE - Only show ad loader when online:
        if PaymentHistory.sharedInstance.paymentInfoVerify() {
            DispatchQueue.main.asyncAfter(deadline: .now()+0.5, execute: {
                App_Protocol.delegateHomeFuncs?.Mp3List(Intex: 4)
                if NetworkManager.sharedInstance.isConnectedToInternet() {
                    loaderProgress.shared.callVu(SourceVu: (UIApplication.shared.keyWindow?.rootViewController)!,adtype: "Reward_Interstitial_AD")
                }
            })
        }
        
        DispatchQueue.main.async {
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
    
    
    
    func sharedImage(sharedUrl:URL) {
        
        let shareTxt = "Play more songs @ \(APP_LINK)"
        let activityViewController = UIActivityViewController(activityItems: [sharedUrl, shareTxt], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop, UIActivity.ActivityType.postToFacebook ]
        
        activityViewController.popoverPresentationController?.sourceRect = self.view.bounds
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.maxY, width: 0, height: 0)
        
        self.present(activityViewController, animated: true, completion: {
            DispatchQueue.main.async {
                self.LoaderVu.close()
            }
        })
        activityViewController.completionWithItemsHandler = { activity, success, items, error in

        }
    }
    
    
    
    @objc func onSliderValChanged(slider: UISlider, event: UIEvent) {
        if let touchEvent = event.allTouches?.first {
            switch touchEvent.phase {
            case .began:
                break
            case .moved:
                let (Dh,Dm,Ds) = self.secondsToHoursMinutesSeconds(Int((slider.value)))
                self.CurrentTime.text = String(format: "%02i:%02i",Dm,Ds)
                break
            case .ended:
                let seconds : Int64 = Int64(PlayerSlider.value)
                let targetTime:CMTime = CMTimeMake(value: seconds, timescale: 1)
                self.player?.seek(to: targetTime)
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.5) {
                    self.totalTime = Int((self.player?.currentItem?.duration.seconds)!-(self.player?.currentItem?.currentTime().seconds)!)
                }
                break
            default:
                break
            }
        }
    }
    
    
    
    
    
}
