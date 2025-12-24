//
//  Mp3CutterVc.swift
//  Music Player
//
//  Created by ajayprasanth on 11/09/24.
//

import UIKit
import AVFoundation

class Mp3CutterVc: UIViewController {
        
//    @IBOutlet weak var StartLbl: UILabel!
//    @IBOutlet weak var EndLbl: UILabel!
    
    @IBOutlet weak var StartLblChange: UILabel!
    @IBOutlet weak var EndLblChange: UILabel!
    
    @IBOutlet weak var StartVu: UIView!
    @IBOutlet weak var EndVu: UIView!
    
    @IBOutlet weak var Startplus: UIImageView!
    @IBOutlet weak var Startminus: UIImageView!
    @IBOutlet weak var Endplus: UIImageView!
    @IBOutlet weak var Endminus: UIImageView!
    
    @IBOutlet weak var PlayIcon: UIButton!
    @IBOutlet weak var PlayImg: UIImageView!
    @IBOutlet weak var mp3CutTime: UILabel!
    
    @IBOutlet weak var mp3AdVu: UIView!
    
    
    
    @IBOutlet weak var playerVu: UIView!
    @IBOutlet weak var mp3CutVu: UIView!
    
    @IBOutlet weak var AudioFileNAme: UILabel!
    
    @IBOutlet weak var mp3CutTimeHeight: NSLayoutConstraint!
    @IBOutlet weak var mp3CutVuHeight: NSLayoutConstraint!
    
    
//    @IBOutlet weak var PlayerSlider: UISlider!
    
    
    var LoaderVu = Music_Player.Loader()
    var player:AVPlayer?
    
    var startTime: Double = 0.0
    var endTime: Double = 0.0
    var timer: Timer?
    var Playertimer: Timer?
    var LineTimer: Timer?
    var totalLineTime:Double = 0.0
    
    var timePeriod: Double = 0.0
    var totalTime:Int = 0
    
    var totalSongTime:Double = 0.0
    var TrimeframeSize:CGFloat = 0.0
    
    var ActualEndpoint:Double = 0.0
    
//    var playstatus:Bool = false
    
    @IBOutlet weak var trimView: TRAudioTrimmerView!
    var musicURL = Bundle.main.url(forResource: "Badass", withExtension: "mp3")
    var fileName:String = ""
    var SelectedSongInfo: SongInfo!
    
    let lightBulb = UIImageView(frame: CGRectMake(100, 100, 50, 50))
    
    let framPercentage  = UIScreen.main.bounds.height/100
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let audioAsset = AVAsset(url: musicURL!)
        trimView.asset = audioAsset
        trimView.delegate = self
        
        self.mp3CutTime.textColor = PrimaryColor
        
        self.playerVu.backgroundColor = PrimaryColor
        self.mp3CutVu.backgroundColor = PrimaryColor
        
        
        self.AudioFileNAme.text = fileName
        
        
    
//        self.PlayerSlider.minimumValue = 0
//        self.PlayerSlider.value = Float(self.startTime)
//        self.PlayerSlider.maximumValue = Float(trimView.endTime!.seconds)

//        self.StartLbl.text = trimView.stringFromTimeInterval(sec: Int(trimView.startTime!.seconds))
//        self.EndLbl.text = trimView.stringFromTimeInterval(sec: Int(trimView.endTime!.seconds))
        
        self.StartLblChange.text = trimView.stringFromTimeInterval(sec: Int(trimView.startTime!.seconds))
        self.EndLblChange.text = trimView.stringFromTimeInterval(sec: Int(trimView.endTime!.seconds))
        self.ActualEndpoint = trimView.endTime!.seconds
        
        totalSongTime = trimView.endTime!.seconds
        
        
        self.StartVu.RoundVu()
        self.EndVu.RoundVu()
        self.Startplus.RoundVu()
        self.Startminus.RoundVu()
        self.Endplus.RoundVu()
        self.Endminus.RoundVu()
        self.playPlayer()
        
        self.mp3CutTime.text = trimView.stringFromTimeInterval(sec: Int(trimView.endTime!.seconds))
        
        self.startTime = trimView.startTime!.seconds
        self.endTime = trimView.endTime!.seconds
        self.timePeriod = trimView.endTime!.seconds
        
        self.DownFolderExistOrNot(FileName:"MP3Cutter")
        
        if let Musiclink:URL = musicURL {
            self.musicURL = Musiclink
            self.fileName = SelectedSongInfo.AudioTitle
        }
        
        
        
        self.playerVu.layer.cornerRadius = self.playerVu.frame.height/2
        self.mp3CutVu.layer.cornerRadius = self.mp3CutVu.frame.height/2
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.9)
//        Xib_Support().BGImageView_PopupXIBVu(MainVu: self.view)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        UIView.animate(withDuration: 0.2, animations: {
            self.view.backgroundColor = UIColor.clear
        })
          
        
        TrimeframeSize = trimView.trimView.frame.width
        
    }
    
    override func viewWillAppear(_ animated: Bool) {

        self.player?.stop()
        App_Protocol.delegatePlayer?.minimisePlayer()
        
        self.mp3CutTimeHeight.constant = framPercentage*8
        self.mp3CutVuHeight.constant = framPercentage*18
        
        
        if PaymentHistory.sharedInstance.paymentInfoVerify() {
            self.mp3AdVu.isHidden = false
            DispatchQueue.main.async {
                GoogleBannerAD.shared.SourceVC = self
                self.mp3AdVu.addSubview(GoogleBannerAD.shared.InitBanner(width: self.view.frame.width, height: self.mp3AdVu.frame.height))
                GoogleBannerAD.shared.loadAd()
            }
        }
    }
    
    
    
    @IBAction func Back(_ sender: Any) {
        App_Protocol.delegatePlayer?.MaximisePlayer()
        navigationController?.popViewController(animated: true)
    }
    
    
    override func viewDidDisappear(_ animated: Bool) {
        self.updateTimer()
        self.player?.stop()
    }
    
}

extension Mp3CutterVc: TRAudioTrimmerViewDelegate {
    
    func didChangePositionBar(_ playerTime: CMTime) {
        
    }
    
    func positionBarStoppedMoving(_ playerTime: CMTime) {
        self.timeUpdate()
    }
    
    func timeUpdate() {
        self.startTime = trimView.startTime!.seconds
        self.endTime = trimView.endTime!.seconds
                
//        self.StartLbl.text = trimView.stringFromTimeInterval(sec: Int(self.startTime))
//        self.EndLbl.text = trimView.stringFromTimeInterval(sec: Int(self.endTime))
        
        self.StartLblChange.text = trimView.stringFromTimeInterval(sec: Int(self.startTime))
        self.EndLblChange.text = trimView.stringFromTimeInterval(sec: Int(self.endTime))
        
        DispatchQueue.main.async {
//            self.playPlayer()
            self.updateTimer()
        }
        
         
//        self.PlayerSlider.value = Float(self.startTime)
                
    }
    
    
    
    func playPlayer() {
        let seconds : Int64 = Int64(trimView.startTime!.seconds)
        let targetTime:CMTime = CMTimeMake(value: seconds, timescale: 1)
        let playerItem = AVPlayerItem(url: musicURL!)
        self.player = AVPlayer(playerItem: playerItem)
        self.player?.seek(to: targetTime)
         
        self.timePeriod = self.endTime-self.startTime
        self.mp3CutTime.text = trimView.stringFromTimeInterval(sec: Int(self.timePeriod))
        self.PlayImg.image = UIImage(named: "PlayCut")
    }
    

    
    @objc func updateTimer() {
        self.player!.pause()
        self.timer?.invalidate()
        self.timer = nil
        self.Playertimer?.invalidate()
        self.Playertimer = nil
        self.PlayImg.image = UIImage(named: "PlayCut")
//        self.playstatus = false
//        self.PlayerSlider.value = 0
        self.playPlayer()
       }
    
    
    @objc func SliderTime() {
        let addvalue = (30+trimView.leftConstraint.constant)
        
        if self.totalTime >= 0 {
            self.totalTime -= 1
//            self.PlayerSlider.value += 1
            self.totalLineTime += 1
//            self.StartLbl.text = "\(trimView.stringFromTimeInterval(sec: Int(self.PlayerSlider.value)))"
            trimView.supportLineConstraint.constant = addvalue+(trimView.insideFrame.frame.width/self.timePeriod)*CGFloat(self.totalLineTime)
        } else {
            if let timer = self.Playertimer {
                self.Playertimer?.invalidate()
                self.Playertimer = nil
                self.totalLineTime = 0
                trimView.supportLineConstraint.constant = addvalue
            }
        }
    }
     
    
    
    
    
    
    func ResetTime() {
        self.Playertimer?.invalidate()
        self.Playertimer = nil
        
        self.timer?.invalidate()
        self.timer = nil
        
//        self.PlayerSlider.minimumValue = 0
//        self.PlayerSlider.value = Float(self.startTime)
        
        self.totalLineTime = 0
    }


    
    @IBAction func Play_Action(_ sender: UIButton) {
        
        self.ResetTime()
         
        if self.PlayImg.image == UIImage(named: "PauseCut") {
            self.player?.pause()
            self.playPlayer()
            self.PlayImg.image = UIImage(named: "PlayCut")
            self.Playertimer?.invalidate()
            self.Playertimer = nil
        } else {
            self.PlayImg.image = UIImage(named: "PauseCut")
            self.player!.play()
            self.totalTime = Int(self.timePeriod)
            
            Playertimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.SliderTime), userInfo: nil, repeats: true)
            
            DispatchQueue.main.async {
                self.timer = Timer.scheduledTimer(timeInterval: self.timePeriod, target: self, selector: #selector(self.updateTimer), userInfo: nil, repeats: false)
            }
        }
        
        
        
//        print("trimView.leftConstraint : ",trimView.leftConstraint.constant)
//        print("trimView.rightConstraint : ",trimView.rightConstraint.constant)
//        print("trimView.insideFrame : ",trimView.insideFrame.frame.width)
//        
//        self.playstatus.toggle()
        
    }
         

    
    @IBAction func Done_Action(_ sender: UIButton) {
        let asset = AVURLAsset(url: musicURL!)
        self.LoaderVu.Load(sourceL: self, lodertxt: "File trimming")
        GetSongFromLibraty.shared.exportAsset(asset: asset, fileName: "\(self.fileName)_\(Date().string(format: "ddMMyyHHmmss"))", start: Int64(self.startTime), end: Int64(self.endTime), completionHandler: { urllink,error in
              
            // ===== BUG 16 FIX: MP3 Clips edit - loader keeps loading =====
            // OLD BUGGY CODE - Loader only closed on success:
            // if let TrimedMusicURL:URL = urllink {
            //     DispatchQueue.main.async {
            //         let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PreviewMp3ViewController") as! PreviewMp3ViewController
            //             vc.musicURL = urllink
            //             vc.fileName = self.fileName 
            //         self.navigationController?.pushViewController(vc, animated: true)
            //         self.LoaderVu.close()
            //         GetAllmp3CutSongs.GetAll()
            //     }
            // }
            // (No error handling - loader kept spinning on error)
            //
            // NEW FIXED CODE - Handle both success and error:
            if let TrimedMusicURL:URL = urllink {
                DispatchQueue.main.async {
                    let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PreviewMp3ViewController") as! PreviewMp3ViewController
                        vc.musicURL = urllink
                        vc.fileName = self.fileName 
                    self.navigationController?.pushViewController(vc, animated: true)
                    self.LoaderVu.close()
                    GetAllmp3CutSongs.GetAll()
                }
            } else {
                DispatchQueue.main.async {
                    self.LoaderVu.close()
                    if let err = error {
                        self.view.makeToast("Error: \(err.localizedDescription)", duration: 2.0, position: .center)
                    } else {
                        self.view.makeToast("Failed to trim audio file", duration: 2.0, position: .center)
                    }
                }
            }
        })
    }
        
    
    
    
    
    
    
    @IBAction func StartTime_Change(_ sender: UIButton) {
        print("sender.tag :",sender.tag)
        switch sender.tag {
        case 0:
            self.startTime -= self.startTime <= 0 ? 0:1
            break
        case 1:
            self.startTime += self.startTime >= self.endTime ? 0:1
            break
        default:
            break
        }
        self.customPlayerTime(startSeconds: Int64(self.startTime), endSecond: Int64(self.endTime))
        
        
        
        DispatchQueue.main.async {
            self.trimView.leftConstraint.constant = self.trimView.leftConstraint.constant+self.trimView.positionConstraint.constant
            
            
            self.trimView.positionConstraint.constant = 0
        }
        
        
    }
    
    
    @IBAction func EndTime_Change(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.endTime -= self.endTime <= self.startTime ? 0:1
            break
        case 1:
            self.endTime += self.endTime < self.ActualEndpoint ? 1:0
            break
        default:
            break
        }
        self.customPlayerTime(startSeconds: Int64(self.startTime), endSecond: Int64(self.endTime))
                
         let trimefValue =  TrimeframeSize-self.calculatePercentage(value: TrimeframeSize, percentageVal: self.endTime/totalSongTime*100)
            self.trimView.rightConstraint.constant = trimefValue
    }
    
    
    
    
    func customPlayerTime(startSeconds:Int64, endSecond:Int64) {
        let targetTime:CMTime = CMTimeMake(value: startSeconds, timescale: 1)
        let playerItem = AVPlayerItem(url: musicURL!)
        self.player = AVPlayer(playerItem: playerItem)
        self.player?.seek(to: targetTime)
        
        self.timePeriod = Double(endSecond-startSeconds)
        self.mp3CutTime.text = trimView.stringFromTimeInterval(sec: Int(self.timePeriod))
        
        self.StartLblChange.text = trimView.stringFromTimeInterval(sec: Int(startSeconds))
        self.EndLblChange.text = trimView.stringFromTimeInterval(sec: Int(endSecond))
        self.updateTimer()
        
        
        DispatchQueue.main.async {
            self.timePeriod = self.endTime-self.startTime
            self.trimView.seek(to: CMTimeMake(value: Int64(self.startTime), timescale: 1))
            self.player?.seek(to: CMTimeMake(value: Int64(self.startTime), timescale: 1))
        }
        
        
    }
    
    
    
    func DownFolderExistOrNot(FileName:String) {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let documentsDirectory = paths[0]
        let docURL = URL(string: documentsDirectory)!
        let dataPath = docURL.appendingPathComponent(FileName)
        if !FileManager.default.fileExists(atPath: dataPath.path) {
            do {
                try FileManager.default.createDirectory(atPath: dataPath.path, withIntermediateDirectories: true, attributes: nil)
            } catch {
                print(error.localizedDescription)
            }
        }
    }
    
    
    
    
    public func calculatePercentage(value:Double,percentageVal:Double)->Double {
        let val = value * percentageVal
        return val / 100.0
    }

    
    
}
