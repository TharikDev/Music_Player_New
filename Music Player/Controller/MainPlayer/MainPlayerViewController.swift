//
//  MainPlayerViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 19/01/24.
//

import UIKit

class MainPlayerViewController: UIViewController, PlayerPopFuncs {
    
    
     
    @IBOutlet var AudioImage: UIImageView!
    @IBOutlet var AudioFrontImage: UIImageView!
    @IBOutlet var AudioFileName: UILabel!
    @IBOutlet var MainPlayerVu: MainPlayerView!
    
    
    @IBOutlet var MusicTable: UITableView!
    @IBOutlet var MusicView: UIView!
    
    @IBOutlet var CloseImg: UIImageView!
    @IBOutlet weak var TableHeight: NSLayoutConstraint!
    
    @IBOutlet var AdBanner: UIView!
    
    
    @IBOutlet var AdBannerConstrain: NSLayoutConstraint!
    @IBOutlet var ImageConstrain: NSLayoutConstraint!
    
    var MusicCell: MusicTableViewCell?
    var SourceVc: PlayerMainViewController!
    var BeganPoint: CGPoint = .zero
    
    var getAudioImage:UIImage!
    var getAudioFileName:String = ""
    
    var timer: Timer?
    var totalTime:Double = 10
    var Favorite: [String] = []
    
    var AudioFileUrl: URL!
    
    var latestDirection: Int = 0
    var ListName: [String] = []
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.MusicView.alpha = 0.0

        self.AudioImage.image = getAudioImage
        self.AudioFileName.text = getAudioFileName
        self.AudioFrontImage.image = getAudioImage
        
        self.MainPlayerVu.SourceVc = SourceVc
        self.MainPlayerVu.PlayerSourceVu = self

        self.ListName = CurrentPlaylist.map({$0.AudioTitle})
        
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handleGesture))
        self.view.addGestureRecognizer(panGesture)
        
        App_Protocol.delegatePlayerPopFuncs = self
        UserDefaults.standard.setValue("MainPlayerViewController", forKey: "CurrentController")
        
        if CGFloat(60*CurrentPlaylist.count) < ScreenHeight-(160+60) {
            self.TableHeight.constant = CGFloat(60*CurrentPlaylist.count)
        } else {
            self.TableHeight.constant = ScreenHeight-(160+60)
        }
        
        self.Favorite = CoreDataModel.sharedInstance.FavSongList(entity: CDFavorite)
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.CloseImg!, colorVu: PrimaryColor)
        
        
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            DispatchQueue.main.async {
                self.AdBannerConstrain.constant = 72
                self.ImageConstrain.constant = 96
                self.AdBanner.isHidden = false
                
//                GoogleBannerAD.shared.SourceVC = self
//                self.AdBanner.addSubview(GoogleBannerAD.shared.InitBanner(width: self.view.frame.width, height: self.AdBanner.frame.height))
//                GoogleBannerAD.shared.loadAd()
                
                IronSourceBanner.sharedInstance.ViewControl = self
                IronSourceBanner.sharedInstance.IronSource_Banner_AdLoad(bannerWidth: Int(ScreenWidth), bannerHeight: Int(self.AdBanner.frame.height))
                
            }
        } else {
            self.AdBannerConstrain.constant = 0
            self.ImageConstrain.constant = 40
            self.AdBanner.isHidden = true
        }
        
        
    }
    
    
    
    @objc func handleGesture(gesture: UIPanGestureRecognizer) {
        let point = gesture.location(in: view)
        
        if gesture.state == UIGestureRecognizer.State.began {
            self.BeganPoint = point
        }
        
        if gesture.state == UIGestureRecognizer.State.ended {
            if (point.x-self.BeganPoint.x) >= 50 {
                self.MusicView.alpha = 1.0
            } else {
                self.MusicView.alpha = 0.0
            }
        }
        
        if gesture.state == UIGestureRecognizer.State.changed {
            self.MusicView.alpha = (point.x-self.BeganPoint.x)/100
        }
        
    }
    
        
    
    
    
    func InitImageStatus() {
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.MainPlayerVu.SleepTimeImg!, colorVu: SleepSwitch ? PrimaryColor:UIColor.white)
        DispatchQueue.main.async {
            self.view.makeToast("Timer is Set", duration: 2.0, position: .center)
        }
    }
    
    func InitISpeedStatus() {
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.MainPlayerVu.SpeedImg!, colorVu: (SpeedSelected == "1.00x") ? UIColor.white:PrimaryColor)
    }
    
    
    
    
    
    
    

    override func viewDidDisappear(_ animated: Bool) {
        DispatchQueue.main.async {
            App_Protocol.delegateFolder?.FavSongsReload()
            self.timer?.invalidate()
            self.timer = nil
            UserDefaults.standard.setValue("PlayerMainViewController", forKey: "CurrentController")
        }
    }

    
    
    override func viewDidAppear(_ animated: Bool) {
//        self.startOtpTimer()
    }
    
    
    
    func SleepTimerCancel() {
        DispatchQueue.main.async {
            ImageTint.sharedInstance.imageTintcolorMethod(img: self.MainPlayerVu.SleepTimeImg!, colorVu: SleepSwitch ? PrimaryColor:UIColor.white)
            self.view.makeToast("Timer is Stopped", duration: 2.0, position: .center)
        }
    }
    
    
    
    
    @IBAction func Dismiss_Action(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    
    func RepeatSong(AudioIntex :Int) {
        self.MainPlayerVu.CurrentPlayedSong(AudioIntex: AudioIntex)
    }
    

    
    func Refresh(AudioIndex:Int) {
        DispatchQueue.main.async {
            self.AudioImage.image = CurrentPlaylist[AudioIndex].artwork
            self.AudioFrontImage.image = CurrentPlaylist[AudioIndex].artwork
            self.AudioFileName.text = CurrentPlaylist[AudioIndex].AudioTitle
            self.MainPlayerVu.PlayerSlider.value = 0
            self.MainPlayerVu.CurrentTime.text = "00:00"
        }
    }
    
    
    func ReSet(AudioIndex:Int) {
        DispatchQueue.main.async {
            self.MainPlayerVu.PlayIcon.image = UIImage(named: "Mainplay")
            self.AudioImage.image = CurrentPlaylist[AudioIndex].artwork
            self.AudioFrontImage.image = CurrentPlaylist[AudioIndex].artwork
            self.AudioFileName.text = CurrentPlaylist[AudioIndex].AudioTitle
            self.MainPlayerVu.PlayerSlider.value = 0
            self.MainPlayerVu.CurrentTime.text = "00:00"
            self.MainPlayerVu.AudioIndex = 0
            ImageTint.sharedInstance.imageTintcolorMethod(img: self.MainPlayerVu.PlayIcon!, colorVu: PrimaryColor)
        }
    }
    
    
    func SleepPopup() {
        self.dismiss(animated: true, completion: nil)
    }
    
    
    func UpdatePlayer() {
        if self.MainPlayerVu.PlayIcon.image == UIImage(named: "Mainplay") {
            self.MainPlayerVu.PlayIcon.image = UIImage(named: "MainPause")
        } else {
            self.MainPlayerVu.PlayIcon.image = UIImage(named: "Mainplay")
        }
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.MainPlayerVu.PlayIcon!, colorVu: PrimaryColor)
    }
    
    
    
    
    
    
 }





////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////




extension MainPlayerViewController: UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return CurrentPlaylist.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
         
          self.MusicCell = (self.MusicTable.dequeueReusableCell(withIdentifier: "Music") as! MusicTableViewCell?)
          self.MusicCell!.SongsLbl.text =  CurrentPlaylist[indexPath.row].AudioTitle
          self.MusicCell!.SongsSubLbl.text = "\(CurrentPlaylist[indexPath.row].Duration)  \(CurrentPlaylist[indexPath.row].Contributor)"
        
          self.MusicCell!.MenuBtn.isHidden = true
          self.MusicCell!.MenuBtnImg.isHidden = true
        
//          self.MusicCell!.MenuBtn.tag = indexPath.row
//          self.MusicCell!.MenuBtn.addTarget(self, action: #selector(MenuOpen_Action), for: .touchUpInside)
        
          return self.MusicCell!
      }

    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        self.AudioImage.image = CurrentPlaylist[indexPath.row].artwork
        self.AudioFileName.text = CurrentPlaylist[indexPath.row].AudioTitle
        self.AudioFrontImage.image = CurrentPlaylist[indexPath.row].artwork
        self.AudioFileUrl = CurrentPlaylist[indexPath.row].SongURL
        
        self.MainPlayerVu.CurrentUrl = CurrentPlaylist[indexPath.row].SongURL
        self.MainPlayerVu.CheckStatus()
            
        App_Protocol.delegatePlayer?.PlaySelected(index: indexPath.row, selectedItem: 1, ListedSongInfo: CurrentPlaylist)
        self.MainPlayerVu.PlayIcon.image = UIImage(named: "MainPause")
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.MainPlayerVu.PlayIcon!, colorVu: PrimaryColor)
    }
    
    
    
    func playerUpdate() {
        self.MainPlayerVu.PlayIcon.image = UIImage(named: "Mainplay")
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.MainPlayerVu.PlayIcon!, colorVu: PrimaryColor)
        SleepSwitch = false
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.MainPlayerVu.SleepTimeImg!, colorVu: SleepSwitch ? PrimaryColor:UIColor.white)
    }

    
    
    
    
    
    
//    @objc func MenuOpen_Action(_ sender: UIButton) {
//        
//        let alert = UIAlertController(title: AllSongInfo[sender.tag].AudioTitle, message: nil, preferredStyle: .actionSheet)
//
//            alert.addAction(UIAlertAction(title: "Play", style: .default , handler:{ (UIAlertAction)in
//                App_Protocol.delegatePlayer?.PlaySelected(index: sender.tag, selectedItem: 1, ListedSongInfo: CurrentPlaylist)
//            }))
//            
//            alert.addAction(UIAlertAction(title: "Add to playlist", style: .default , handler:{ (UIAlertAction)in
////                Xib_Support().AddPlayListXIBPreView(MainVu: self.view, Path: AllSongInfo[sender.tag].SongURL.path.components(separatedBy: "/Documents")[1])
//                
////                if CoreDataModel.sharedInstance.AllPlayListName(entity: CDPlaylist).map({$0.name!}).count > 0 {
//                    Xib_Support().AddPlayListXIBPreView(MainVu: self, Path: "\(AllSongInfo[sender.tag].SongURL.path.components(separatedBy: "/Documents").count == 2 ?  AllSongInfo[sender.tag].SongURL.path.components(separatedBy: "/Documents")[1]:AllSongInfo[sender.tag].SongURL.description.components(separatedBy: "id=")[1])")
////                } else {
////                    self.view.makeToast("Create Playlist to add songs", duration: 2.0, position: .center)
////                }
//                
//            }))
//                
//        
//            alert.addAction(UIAlertAction(title: PlayerLIstSupport.shared.CheckValue(self.Favorite,CurrentPlaylist[sender.tag].AudioTitle,0), style: .default , handler:{ (UIAlertAction)in
////                DispatchQueue.main.async {
//                
//                
//                    DispatchQueue.main.async {
//                        PlayerLIstSupport.shared.DeleteFav(FileName: CurrentPlaylist[sender.tag].AudioTitle, AllFavSongs: self.Favorite, completion: {_ in
//                            self.view.makeToast("Song added in Favourites list", duration: 2.0, position: .center)
//                        })
//                    }
//                    
//                    
////                    let Path = AllSongInfo[sender.tag].SongURL.path.components(separatedBy: "/Documents")[1]
////                    CoreDataModel.sharedInstance.InsertFavSongs(CDFavorite, songUrl: Path)
////                }
//            }))
//        
//            alert.addAction(UIAlertAction(title: "Share", style: .default , handler:{ (UIAlertAction)in
//                PlayerLIstSupport.shared.sharedImage(sharedUrl: CurrentPlaylist[sender.tag].SongURL, viewcontroller: self)
//            }))
//        
//        
//        
//            alert.addAction(UIAlertAction(title: "Cancel", style: .destructive, handler:{ (UIAlertAction)in
//
//            }))
//
//        if let popoverController = alert.popoverPresentationController {
//            popoverController.sourceView = self.view
//            popoverController.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
//            popoverController.permittedArrowDirections = []
//        }
//        
//            self.present(alert, animated: true, completion: {
//        })
//    }
    
    
  
    
//    
//    func getDocumentsDirectory() -> NSString {
//        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
//        let documentsDirectory = paths[0]
//        return documentsDirectory as NSString
//    }
    
    
    
    func NextANDprevious_Action(Index:Int) {
        self.MainPlayerVu.NextPreviusFunc(Index: Index) 
    }
    
 
}
