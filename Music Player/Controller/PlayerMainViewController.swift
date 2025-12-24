//
//  PlayerMainViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 21/02/24.
//

import UIKit
import AVFoundation

class PlayerMainViewController: UIViewController, PlayerFunc {
    
    
    @IBOutlet var PlayerVu: Playerview!
    @IBOutlet var AdFrame: UIView!
    @IBOutlet var AdDivider: UILabel!
    @IBOutlet weak var AudioConstrain: NSLayoutConstraint!
    @IBOutlet weak var ProgressInnerVu: UILabel!
    @IBOutlet weak var viewDrag: UIView!
    @IBOutlet weak var viewDragImage: UIImageView!
    @IBOutlet weak var ImageBG: UIImageView!
    
    
    var FilteredFav: [SongInfo] = []
    var ListName: [String] = []
    var PlaysongName:String = ""
    
    // 
    override func viewDidLoad() {
        super.viewDidLoad()
        self.PlayerVu.transform = CGAffineTransform(translationX: 0 , y: 164)
        self.AdFrame.transform = CGAffineTransform(translationX: 0 , y: 164)
        self.AdDivider.transform = CGAffineTransform(translationX: 0 , y: 164)
        
        
        
        App_Protocol.delegatePlayer = self
        
        self.PlayerVu.Source = self
        self.PlayerVu.ViewShadow(0, color: UIColor.black.withAlphaComponent(0.7))
        //        self.PlayerVu.PlayerScale.constant = UIScreen.main.bounds.width
        
        self.PlayerVu.PlayerScale.constant = ScreenWidth
        
        viewDrag.layer.borderColor = UIColor.gray.cgColor
        viewDrag.layer.borderWidth = 1.0
        
        DispatchQueue.main.async {
            if PaymentHistory.sharedInstance.paymentInfo() {
                GoogleBannerAD.shared.SourceVC = self
                self.AdFrame.addSubview(GoogleBannerAD.shared.InitBanner(width: self.view.frame.width, height: self.AdFrame.frame.height))
                GoogleBannerAD.shared.loadAd()
                
//                IronSourceBanner.sharedInstance.ViewControl = self
//                IronSourceBanner.sharedInstance.IronSource_Banner_AdLoad(bannerWidth: Int(ScreenWidth), bannerHeight: Int(self.AdFrame.frame.height))
            }
        }
        
        self.Viewpan()
        self.ProgressInnerVu.backgroundColor = PrimaryColor
        
        // Listen for purchase/restore completion to update ad visibility
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateAdVisibility),
            name: NSNotification.Name("UpdateAdVuImg"),
            object: nil
        )
    }
    
    @objc func updateAdVisibility() {
        // Hide ads if subscription is active after restore/purchase
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            if !PaymentHistory.sharedInstance.paymentInfo() {
                // Subscription is active, hide ads
                UIView.animate(withDuration: 0.3) {
                    self.AdFrame.isHidden = true
                }
            }
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
        

    
    
    func ColorReload() {
        self.ProgressInnerVu.backgroundColor = PrimaryColor
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
    }
    
    
    func MaximisePlayer() {
        self.ProgressInnerVu.backgroundColor = PrimaryColor
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
        
        if self.PlayerVu.SongName.text! != "" || Player.sharedInstance.player?.timeControlStatus == .playing {
            if NetworkManager.sharedInstance.isConnectedToInternet() && PaymentHistory.sharedInstance.paymentInfo() {
                UIView.animate(withDuration: 0.30, animations: {
                    self.PlayerVu.transform = CGAffineTransform(translationX: 0 , y: -60)
                    self.AdFrame.transform = CGAffineTransform(translationX: 0 , y: -60)
                    self.AdDivider.transform = CGAffineTransform(translationX: 0 , y: -60)
                    self.AdFrame.isHidden = false
                })
            } else {
                UIView.animate(withDuration: 0.30, animations: {
                    self.PlayerVu.transform = CGAffineTransform(translationX: 0 , y: 0)
                    self.AdFrame.transform = CGAffineTransform(translationX: 0 , y: 0)
                    self.AdDivider.transform = CGAffineTransform(translationX: 0 , y: 0)
                    self.AdFrame.isHidden = true
                })
            }
        
            
            UIView.animate(withDuration: 0.30, animations: {
                if NetworkManager.sharedInstance.isConnectedToInternet() && PaymentHistory.sharedInstance.paymentInfo() {
                    self.AudioConstrain.constant = 130
                } else {
                    self.AudioConstrain.constant = 60
                }
                self.view.layoutIfNeeded()
            })
            
            
            if Player.sharedInstance.player?.timeControlStatus == .playing {
                UIView.animate(withDuration: 0.30, animations: {
                    self.viewDrag.alpha = 0.0
                    self.view.layoutIfNeeded()
                })
            }
        }
    }
    
    
    
    
    
    func minimisePlayer() {
        UIView.animate(withDuration: 0.30, animations: {
            self.PlayerVu.transform = CGAffineTransform(translationX: 0 , y: 164)
            self.AdFrame.transform = CGAffineTransform(translationX: 0 , y: 164)
            self.AdDivider.transform = CGAffineTransform(translationX: 0 , y: 164)
            self.AdFrame.isHidden = false
        })
        
        UIView.animate(withDuration: 0.30, animations: {
            self.AudioConstrain.constant = 0
            self.view.layoutIfNeeded()
        })
    }
    
    
    
    
    func minimisePlayerAndReset() {
        UIView.animate(withDuration: 0.30, animations: {
            self.PlayerVu.transform = CGAffineTransform(translationX: 0 , y: 164)
            self.AdFrame.transform = CGAffineTransform(translationX: 0 , y: 164)
            self.AdDivider.transform = CGAffineTransform(translationX: 0 , y: 164)
            self.AdFrame.isHidden = false
        })
        
        
        UIView.animate(withDuration: 0.30, animations: {
//            self.PlayerVu.SongName.text = "" 
            self.AudioConstrain.constant = 0
            self.view.layoutIfNeeded()
        })
        
        if Player.sharedInstance.player?.timeControlStatus == .playing {
            self.viewDrag.rotate()
            UIView.animate(withDuration: 0.30, animations: {
                self.viewDrag.alpha = 1.0
                self.view.layoutIfNeeded()
            })
        } else {
            self.PlaysongName = self.PlayerVu.SongName.text!
            self.viewDrag.alpha = 0.0
        }
        
    }
    
    
    
    
    func RemoveBottomPlayer() {
        UIView.animate(withDuration: 0.30, animations: {
            self.viewDrag.alpha = 0.0
            self.view.layoutIfNeeded()
        })
    }
    
    
    
    func playVu() {
        
        if PlayerVu.SongName.text != "" {
            self.ProgressInnerVu.backgroundColor = PrimaryColor
            UIView.animate(withDuration: 0.30, animations: {
                if NetworkManager.sharedInstance.isConnectedToInternet() && PaymentHistory.sharedInstance.paymentInfo() {
                    self.PlayerVu.transform = CGAffineTransform(translationX: 0 , y: -60)
                    self.AdFrame.transform = CGAffineTransform(translationX: 0 , y: -60)
                    self.AdDivider.transform = CGAffineTransform(translationX: 0 , y: -60)
                    self.AdFrame.isHidden = false
                } else {
                    self.PlayerVu.transform = CGAffineTransform(translationX: 0 , y: 0)
                    self.AdFrame.transform = CGAffineTransform(translationX: 0 , y: 0)
                    self.AdDivider.transform = CGAffineTransform(translationX: 0 , y: 0)
                    self.AdFrame.isHidden = true
                }
            })

            UIView.animate(withDuration: 0.30, animations: {
                if NetworkManager.sharedInstance.isConnectedToInternet() && PaymentHistory.sharedInstance.paymentInfo() {
                    self.AudioConstrain.constant = 130
                } else {
                    self.AudioConstrain.constant = 60
                }
                self.view.layoutIfNeeded()
            }, completion: {_ in
                self.PlayerVu.PlayIcon.image = UIImage(named: "pause")
                ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
            })
          }
        

            UIView.animate(withDuration: 0.30, animations: {
                self.viewDrag.alpha = 0.0
                self.view.layoutIfNeeded()
            })
        
    }


    

    override func viewDidAppear(_ animated: Bool) {
        DispatchQueue.main.asyncAfter(deadline: .now()+2.0) {
            if Player.sharedInstance.player?.timeControlStatus == .playing {
                self.PlayerVu.PlayIcon.image = UIImage(named: "pause")
                if self.PlayerVu.timer == nil {
                    self.PlayerVu.startOtpTimer()
                }
            } else {
                self.PlayerVu.PlayIcon.image = UIImage(named: "play")
            }
            ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
        }
            
        
        
        if PaymentHistory.sharedInstance.paymentInfo() && UserDefaults.standard.string(forKey: "SharePopup") == Date.current.string(format: "dd-MM-yyyy") {
            Xib_Support().AdFreeVu_PopupXIBVu(sourceVu: self)
            UserDefaults.standard.setValue("", forKey: "SharePopup")
        }
        
        
        
        if UserDefaults.standard.string(forKey: "Popupdate") ?? "" ==  Date.current.string(format: "dd-MM-yyyy") {
            UserDefaults.standard.setValue("", forKey: "Popupdate")
            Xib_Support().PopupFeedback_VuXIBVu(sourceVu: self)
        }
        

        
    }
     
    
    
    
    func NeedImprovement_Action() {
        Xib_Support().FeedbackPopup_VuXIBVu(sourceVu: self)
    }
    
    func Yes_good_Action() {
        Xib_Support().AfterRaiings_VuXIBVu(sourceVu: self)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.DidLoadImage()
    }
     
    
    
    func DidLoadImage() {
        if let SourceIMage:UIImage = UIImage(contentsOfFile: "BG.png".BackgroundImgUrl()) {
            self.ImageBG.image = SourceIMage
        } else {
            self.ImageBG.image = nil
        }
    }
    
    func ReloadMiniplayer() {
        if self.viewDrag.alpha == 1.0 {
            self.viewDrag.rotate()
        } 
    }
    
    
    
    func resetPlayer() {
        DispatchQueue.main.async {
            Player.sharedInstance.playerItem = nil
            Player.sharedInstance.player?.pause()
            UIView.animate(withDuration: 0.30, animations: {
                self.PlayerVu.transform = CGAffineTransform(translationX: 0 , y: 0)
                self.AdFrame.transform = CGAffineTransform(translationX: 0 , y: 0)
            })
            
            UIView.animate(withDuration: 0.30, animations: {
                self.AudioConstrain.constant = 0
                self.view.layoutIfNeeded()
            }, completion: {_ in
                self.PlayerVu.PlayIcon.image = UIImage(named: "play")
            })
        }
        self.viewDrag.alpha = 0.0
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
    }
    
    
    
    
    func PlaySelected(index:Int,selectedItem:Int,ListedSongInfo: [SongInfo]) {
        CurrentPlaylist = ListedSongInfo
        
        Player.sharedInstance.InitPlay(SongDetail: CurrentPlaylist[index])
        App_Protocol.delegateHomeFuncs?.reloadTable()
        self.PlayerVu.CurrentPlayItem = CurrentPlaylist[index]
        self.PlayerVu.startOtpTimer()
        DispatchQueue.main.async {
            self.PlayerVu.SongName.text = ListedSongInfo[index].AudioTitle
            self.viewDragImage.image =  ListedSongInfo[index].artwork
            self.PlayerVu.SongSubLbl.text = "\(CurrentPlaylist[index].Duration)  \(CurrentPlaylist[index].Contributor)"
            
            if self.viewDrag.alpha == 1.0 {
                self.viewDragImage.image = ListedSongInfo[index].artwork
                self.PlayerVu.PlayIcon.image = UIImage(named: "pause")
                ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
            } else {
                self.playVu()
            }
            
        }
    }

    
    
    
    func PlaySelectedUpdate(index:Int) {
        DispatchQueue.main.async {
            if CurrentPlaylist.count > index {
                self.PlayerVu.SongName.text = CurrentPlaylist[index].AudioTitle
                self.viewDragImage.image =  CurrentPlaylist[index].artwork
                self.PlayerVu.SongSubLbl.text = "\(CurrentPlaylist[index].Duration)  \(CurrentPlaylist[index].Contributor)"
                self.PlayerVu.PlayIcon.image = UIImage(named: "play")
                self.PlayerVu.CurrentPlayItem = CurrentPlaylist[index]
                self.PlayerVu.timer?.invalidate()
                self.PlayerVu.timer = nil
                self.PlayerVu.PlayerScale.constant = UIScreen.main.bounds.width
            }
        }
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
    }
    
    
    func ReSet(index:Int) {
        DispatchQueue.main.async {
            self.PlayerVu.SongName.text = CurrentPlaylist[index].AudioTitle
            self.viewDragImage.image =  CurrentPlaylist[index].artwork
            self.PlayerVu.SongSubLbl.text = "\(CurrentPlaylist[index].Duration)  \(CurrentPlaylist[index].Contributor)"
            self.PlayerVu.CurrentPlayItem = CurrentPlaylist[index]
            self.PlayerVu.PlayIcon.image = UIImage(named: "play")
            self.PlayerVu.AudioIndex = 0
            self.PlayerVu.PlayerScale.constant = 0
            self.PlayerVu.timer?.invalidate()
            self.PlayerVu.timer = nil
            self.PlayerVu.PlayerScale.constant = UIScreen.main.bounds.width
        }
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
    }
    
    
    
    
    
    
    func UpdatePlayer() {
        if Player.sharedInstance.player?.timeControlStatus == .paused {
            
//        if self.PlayerVu.PlayIcon.image == UIImage(named: "play") {
            self.PlayerVu.PlayIcon.image = UIImage(named: "pause")
        } else {
            self.PlayerVu.PlayIcon.image = UIImage(named: "play")
        }
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
    }
    
   

    
    func Previous_Act() {
        self.PlayerVu.PreviousRun_Act()
    }
    
    func Next_Action() {
        self.PlayerVu.NextRun_Action() 
    }
    
    
    func PlayerUpdate() {
        self.PlayerVu.PlayIcon.image = UIImage(named: "play")
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.PlayerVu.PlayIcon!, colorVu: PrimaryColor)
    }
    
    
}






extension PlayerMainViewController {
    
    func Viewpan() {
        viewDrag.layer.cornerRadius = viewDrag.frame.width/2
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(draggedView(_:)))
           viewDrag.isUserInteractionEnabled = true
           viewDrag.addGestureRecognizer(panGesture)
    }
    
    
    @objc func draggedView(_ sender:UIPanGestureRecognizer) {
        self.view.bringSubviewToFront(viewDrag)
        let translation = sender.translation(in: self.view)
        viewDrag.center = CGPoint(x: viewDrag.center.x + translation.x, y: viewDrag.center.y + translation.y)
        sender.setTranslation(CGPoint.zero, in: self.view)
    }
    
    
    @IBAction func RoundPopup_Action(_ sender: Any) {
//        self.PlayerVu.SongName.text = self.PlaysongName
        self.MaximisePlayer()
    }
    
    
}

