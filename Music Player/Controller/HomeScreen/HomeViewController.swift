
//
//  HomeViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 02/11/23.
//

import UIKit
import AVFoundation
import MediaPlayer
import Toast_Swift
import AppTrackingTransparency
import SwiftUI

class HomeViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIViewControllerTransitioningDelegate, UIDocumentPickerDelegate, HomeFuncs {

//    @IBOutlet weak var importMusic: UIView!
    @IBOutlet var TitleCollection: UICollectionView!
    @IBOutlet weak var AudioConstrain: NSLayoutConstraint!
    
    @IBOutlet weak var SearchTxt: UITextField!
    @IBOutlet var MusicTable: UITableView!
    @IBOutlet var importVideo: UIView!
    @IBOutlet var PermissionVu: UIView!
    @IBOutlet var importBtn: UIButton!
    @IBOutlet var PermissionBtn: UIButton!
    @IBOutlet var Nofolder: UILabel!
    
    @IBOutlet var Subscriptionview: UIView!
    @IBOutlet var AdVuImg: UIImageView!
    @IBOutlet weak var Mp3Btn: UIButton!
    
//    @IBOutlet var PlaylistVideo: UIView!
//    @IBOutlet var ListVu: UIView!
    
    
    @IBOutlet var CloseIcon: UIImageView!
    @IBOutlet var CloseBtn: UIButton!
    
    var LoaderVu = Music_Player.Loader()
    
    var PlayLists:[AllPlayList] = []
    var SongCount:[Int] = []
        
    
    
    
    var ListName: [String] = []
    var VideoCount:[Int] = []
    var Folder_Count:[String] = []
    var playerItem:AVPlayerItem? = nil
    var player: AVPlayer?

    var MusicCell: MusicTableViewCell?
    var MyLibraryCell:MyLibraryCollectionViewCell!
    
    private let titles = ["Songs", "Artists", "Albums", "Folders", "MP3 Clips"]
    var selectedItem:Int = 0
    var presentTransition: UIViewControllerAnimatedTransitioning?
    
    var ListedSongInfo:[SongInfo] = []
    var FilteredFav: [SongInfo] = []
    var Favorite: [String] = []
    var SearchEnable: Bool = false
    
    
    

    
    private func checkPermissionForMusic() -> Bool {
        switch MPMediaLibrary.authorizationStatus() {
        case .notDetermined:
            return false
        default:
            return true
        }
    }
    
    
    
     

    override func viewDidLoad() {
        super.viewDidLoad()
        self.ConfigHome()
        
        let leftSwipe = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        leftSwipe.direction = .left
        self.view.addGestureRecognizer(leftSwipe)
        
        // Create right swipe gesture recognizer
        let rightSwipe = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
            rightSwipe.direction = .right
        self.view.addGestureRecognizer(rightSwipe)
                 
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.9)
        self.PermissionVu.isHidden = checkPermissionForMusic()
        
    }
    
    

    
    func ConfigHome() {
        self.SearchTxt.delegate = self
        App_Protocol.delegateHomeFuncs = self
        
        ListedSongInfo = AllSongInfo.sorted(by: {$0.AudioTitle < $1.AudioTitle })
        self.ListName = ListedSongInfo.map({$0.AudioTitle})
        
        self.initVideos()
        self.DownFolderExistOrNot()
        
        // Listen for purchase/restore completion to update AdVuImg
        // Since .overCurrentContext doesn't trigger viewWillAppear/viewDidAppear on dismiss
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateAdVuImg),
            name: NSNotification.Name("UpdateAdVuImg"),
            object: nil
        )
    }
    
    @objc func updateAdVuImg() {
        // Ensure Verifypay() is called on main thread when view is visible
        DispatchQueue.main.async { [weak self] in
            self?.Verifypay()
        }
    }
    
    
    
    override func viewDidDisappear(_ animated: Bool) {
        Cutterplayer.sharedInstance.player?.stop()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.InitFolder()
        
        // ATT is now requested after onboarding completes, not here
        // This prevents showing ATT every time the view appears
        
        self.SwapAction(Index:0)
        
        self.importBtn.backgroundColor = PrimaryColor
        self.importBtn.layer.cornerRadius = 10
         
        self.Mp3Btn.backgroundColor = PrimaryColor
        self.Mp3Btn.layer.cornerRadius = 10
        
        self.PermissionBtn.backgroundColor = PrimaryColor
        self.PermissionBtn.layer.cornerRadius = 10

        if is_subscription_enabled == "0" {
            Subscriptionview.isHidden = true
        } else {
            Subscriptionview.isHidden = false
        }
        
        if self.selectedItem == 4 {
            self.SwapAction(Index: self.selectedItem)
        }
        
        self.Verifypay()
        self.TitleCollection.reloadData()
        self.MusicTable.reloadData()
        
    }
    
    
    func Verifypay() {
        if PaymentHistory.sharedInstance.paymentInfo() {
            AdVuImg.image = UIImage(named: "AdIcon")
        } else {
            AdVuImg.image = UIImage(named: "info-bold")
        }
    }
    
    func AddSongs(PlaylistName:String) {
        if AllSongInfo.count > 0 {
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayListSongs") as! PlayListSongs
                vc.PlaylistName = PlaylistName
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }

    
    
    func initVideos() {
        Folder_Count = []
        VideoCount = []
        
        for item in ALLFOLDER {
            VideoCount.append(FileFolderManage.getSignatureListUrl(FolderNAme: item).count)
            if VideoCount.count == 0 {
                ALLFOLDERNAME = ALLFOLDERNAME.filter(){$0 != item}
            }
        }
        
        
        ALLFOLDERNAME = ALLFOLDERNAME.filter(){$0 != "Document"}
        ALLFOLDERNAME = ALLFOLDERNAME.filter(){$0 != "Downloads"}
        ALLFOLDERNAME = ALLFOLDERNAME.filter(){$0 != "MP3Cutter"}
        
        for i in 0..<ALLFOLDERNAME.count {
            Folder_Count.append("\(ALLFOLDERNAME[i])**\(VideoCount[i])**\(ALLFOLDER[i])")
        }
        
        Folder_Count = Folder_Count.sorted(by: {$0 < $1})
        self.MusicTable.reloadData()
        
        self.importVideo.isHidden = AllSongInfo.count > 0
        self.MusicTable.isHidden = AllSongInfo.count <= 0
        self.TitleCollection.isHidden = AllSongInfo.count <= 0
        self.SwapAction(Index: self.selectedItem)
        
        
        if !checkPermissionForMusic() {
            self.importVideo.isHidden = true
            self.MusicTable.isHidden = true
        }
        self.Survey_form()
    }
    
    
     
    func Survey_form() {
        if UserDefaults.standard.string(forKey: "Survey_form") != Date().string(format: "dd-MM-yyyy") && UserDefaults.standard.integer(forKey: "Survey_ActiveCount") < 10 && !UserDefaults.standard.bool(forKey: "Survey_formStatus") {
            UserDefaults.standard.setValue(UserDefaults.standard.integer(forKey: "Survey_ActiveCount")+1, forKey: "Survey_ActiveCount")
            if UserDefaults.standard.integer(forKey: "Survey_ActiveCount") == 5 {
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2) {
                    UserDefaults.standard.setValue(true, forKey: "Survey_formStatus")
                    Xib_Support().Survey_VuXIBunc(SourceVu: self)
                }
            }
        }
    }
    
    
    
    func InitFolder() {
        Folder_Count = []
        VideoCount = []
        
        for i in 0 ..< ALLFOLDER.count {
            VideoCount.append(FileFolderManage.getSignatureListUrl(FolderNAme: ALLFOLDER[i]).count)
            if VideoCount[i] == 0 {
                ALLFOLDERNAME = ALLFOLDERNAME.filter(){$0 != ALLFOLDER[i].replacingOccurrences(of: "/", with: "")}
            }
        }
        
        ALLFOLDERNAME = ALLFOLDERNAME.filter(){$0 != "Document"}
        ALLFOLDERNAME = ALLFOLDERNAME.filter(){$0 != "Downloads"}
        ALLFOLDERNAME = ALLFOLDERNAME.filter(){$0 != "MP3Cutter"}
        
        
        for i in 0..<ALLFOLDERNAME.count {
            Folder_Count.append("\(ALLFOLDERNAME[i])**\(VideoCount[i])**\(ALLFOLDER[i])")
        }
        
        self.importVideo.isHidden = AllSongInfo.count > 0
        self.MusicTable.isHidden = AllSongInfo.count <= 0
        self.TitleCollection.isHidden = AllSongInfo.count <= 0
        
        if !checkPermissionForMusic() {
            self.importVideo.isHidden = true
            self.MusicTable.isHidden = true
        }
        
        
    }
    
    
    
    @objc func handleSwipe(_ gestureRecognizer: UISwipeGestureRecognizer) {
        
            if gestureRecognizer.direction == .left {
                if self.selectedItem < 4 {
                    self.selectedItem = self.selectedItem+1
                }
            } else if gestureRecognizer.direction == .right {
                if self.selectedItem > 0 {
                    if self.selectedItem == 4 {
                        Cutterplayer.sharedInstance.player?.stop()
                    }
                    self.selectedItem = self.selectedItem-1
                }
            }
        
        if PaymentHistory.sharedInstance.paymentInfo() {
            ClickBasis.shared.Click_Monitor()
          } else {
             UserDefaults.standard.setValue(0, forKey: "ClickCount")
          }
          
        DispatchQueue.main.async {
            self.TitleCollection.reloadData()
            self.SwapAction(Index: self.selectedItem)
            let indexPath = IndexPath(row: self.selectedItem, section: 0)
            self.TitleCollection.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        }
        App_Protocol.delegateHomeFuncs?.reloadTable()
        
    }
    
    
    
    override func viewDidAppear(_ animated: Bool) {
           self.RefreshFavs()
        
        UIView.animate(withDuration: 0.2, animations: {
            self.view.backgroundColor = UIColor.clear
        })
        
        if !UserDefaults.standard.bool(forKey: "Apppopup") && UserDefaults.standard.bool(forKey: "PermissionDenied") {
            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()) {
                UserDefaults.standard.setValue(true, forKey: "Apppopup")
            }
        }
        
        // Don't show IAP here - it's now shown after onboarding (before Home)
        // self.OfferOPen()
        
        if UserDefaults.standard.string(forKey: Date().string(format: "dd-MM-yyyy")) != Date().string(format: "dd-MM-yyyy") {
            UserDefaults.standard.setValue(UserDefaults.standard.integer(forKey: "OpenNotification")+1, forKey: "OpenNotification")
            if UserDefaults.standard.integer(forKey: "OpenNotification") == 2 {
                DispatchQueue.main.async {
                    if !UserDefaults.standard.bool(forKey: "initNotification") {
                        UserDefaults.standard.setValue(true, forKey: "initNotification")
                        NotificationConfig.shared.initNotification()
                    }
                }
            }
        }

        self.Verifypay()
    }
    
    
    func RefreshFavs() {
        self.Favorite = CoreDataModel.sharedInstance.FavSongList(entity: CDFavorite)
        if self.Favorite.count >= 0 {
            self.FilteredFav = AllSongInfo.filter({Favorite.contains($0.SongURL.path.components(separatedBy: "/Documents").count == 2 ?  $0.SongURL.path.components(separatedBy: "/Documents")[1]:$0.SongURL.description.components(separatedBy: "id=")[1])})
        }
    }

    
    func OfferOPen() {
        if !UserDefaults.standard.bool(forKey: "PremiumPayViewed") && NetworkManager.sharedInstance.isConnectedToInternet() {
            // Create your SwiftUI view
            let premiumView = MusicPlayerIAPView() // Replace with your actual SwiftUI view name
            
            // Wrap it in UIHostingController
            let hostingController = IAPHostingController(rootView: premiumView)
            hostingController.onDismiss = { [weak self] in
                self?.showPlayerAndBannerAds()
            }
            
            // Hide player and banner ads before presenting IAP
            hidePlayerAndBannerAds()
            
            // Use overFullScreen to ensure IAP screen overlays player and banner ads
            hostingController.modalPresentationStyle = .overFullScreen
            hostingController.modalTransitionStyle = .crossDissolve
            
            // Present it
            self.present(hostingController, animated: true, completion: nil)
        }
    }
    
//    func OfferOPen() {
//        if !UserDefaults.standard.bool(forKey: "PremiumPayViewed") && NetworkManager.sharedInstance.isConnectedToInternet() {
//            if kIpad {
//                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PremiumPayViewiPAd") as! PremiumPayViewController
//                    vc.modalPresentationStyle = .overCurrentContext
//                    vc.modalTransitionStyle = .crossDissolve
//                  self.present(vc, animated: true, completion: nil)
//              } else {
//                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PremiumPayViewController") as! PremiumPayViewController
//                    vc.modalPresentationStyle = .overCurrentContext
//                    vc.modalTransitionStyle = .crossDissolve
//                  self.present(vc, animated: true, completion: nil)
//              }
//        }
//    }
    
    
    
    
    @IBAction func Playlist_Action(_ sender: Any) {
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayListViewController") as! PlayListViewController
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func Mp3List_Action(_ sender: Any) {
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SongselectVC") as! SongselectVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    
    @IBAction func subScrip_Action(_ sender: Any) {
        
        // Always show IAP screen when AdVuImg button is tapped (for purchase or subscription details)
        let premiumView = MusicPlayerIAPView()
        let hostingController = IAPHostingController(rootView: premiumView)
        hostingController.onDismiss = { [weak self] in
            self?.showPlayerAndBannerAds()
        }
        
        // Hide player and banner ads before presenting IAP
        hidePlayerAndBannerAds()
        
        // Use overFullScreen to ensure IAP screen overlays player and banner ads
        hostingController.modalPresentationStyle = .overFullScreen
        hostingController.modalTransitionStyle = .crossDissolve
        
        self.present(hostingController, animated: true, completion: nil)
        
//        if PaymentHistory.sharedInstance.paymentInfo() {
//            // User already has premium - show their subscription details
//            let premiumView = MusicPlayerIAPView()
//            let hostingController = UIHostingController(rootView: premiumView)
//            
//            hostingController.modalPresentationStyle = .overCurrentContext
//            hostingController.modalTransitionStyle = .crossDissolve
//            hostingController.view.backgroundColor = .clear
//            
//            self.present(hostingController, animated: true, completion: nil)
//        } else {
//            Xib_Support().subscriptionInfo_PopupXIBVu(MainVu: self.view)
//        }
        
        
//        if PaymentHistory.sharedInstance.paymentInfo() {
//            
//            if kIpad {
//                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SubscriptionViewiPAd") as! SubscriptionViewController
//                self.navigationController?.pushViewController(vc, animated: true)
//            } else {
//                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SubscriptionViewController") as! SubscriptionViewController
//                self.navigationController?.pushViewController(vc, animated: true)
//            }
//        } else {
//            Xib_Support().subscriptionInfo_PopupXIBVu(MainVu: self.view)
//        }
    }
    
    
    @IBAction func moreMenu_Action(_ sender: Any) {
        Xib_Support().MenuVuPopupXIBPreView(MainVu: self)
    }
    
    
    @IBAction func Menu_Action(_ sender: Any) {
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SettingsViewController") as! SettingsViewController
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func Search_Action(_ sender: Any) {
        self.search_Call()
    }
    
    @IBAction func OpenSongList_Action(_ sender: Any) {
        App_Protocol.delegatePlayer?.minimisePlayer()
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SongselectVC") as! SongselectVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    
    
    
    @IBAction func Permission_Action(_ sender: Any) {
        self.PermissionCall()
    }
    
    func PermissionCall() {
        let imageFrame = CGRect(x: Int(ScreenWidth/2)-25, y: Int(ScreenHeight-125), width: 50, height: 50)
        guard let confettiImageView = UIImageView.fromGif(frame: imageFrame, resourceName: "loader") else { return }
                   self.view.addSubview(confettiImageView)
                   confettiImageView.startAnimating()
        
        MediaUpdateSongs.Shared.fetchAllMusic(completion: { results,error in
            self.ConfigHome()
            GetAllmp3CutSongs.GetAll()
            confettiImageView.removeFromSuperview()
            if AllSongInfo.count == 0 {
                self.view.makeToast("No songs found", duration: 2.0, position: .center)
            } else {
                self.view.makeToast("Songs Imported Successfully", duration: 2.0, position: .center)
            }
            
            let status = MPMediaLibrary.authorizationStatus()
            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1.0) {
                if status.rawValue != 3 {
                    self.view.makeToast("No songs found", duration: 2.0, position: .center)
                }
            }
        })
        self.PermissionVu.isHidden = true
    }
    
    
    @IBAction func Import_Action(_ sender: Any) {
             
        let status = MPMediaLibrary.authorizationStatus()
        if status.rawValue == 0 {
            self.PermissionCall()
        } else {
            let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)

                alert.addAction(UIAlertAction(title: "Sync From Mac", style: .default , handler:{ (UIAlertAction)in
                    
                    let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SyncViewController") as! SyncViewController
                    self.present(vc, animated: true, completion: nil)
                    
                }))
            
               if MPMediaLibrary.authorizationStatus() != .authorized {
                    alert.addAction(UIAlertAction(title: "From Gallary", style: .default , handler:{ (UIAlertAction)in
                        self.Gallery_Action()
                    }))
                }

                alert.addAction(UIAlertAction(title: "From Files", style: .default , handler:{ (UIAlertAction)in

                    let controller = UIDocumentPickerViewController(documentTypes: ["public.audio"], in: .import)
                        controller.delegate = self
                        controller.allowsMultipleSelection = true
                    self.present(controller, animated: false)

                }))

                alert.addAction(UIAlertAction(title: "Cancel", style: .destructive, handler:{ (UIAlertAction)in

                }))

            if let popoverController = alert.popoverPresentationController {
                popoverController.sourceView = self.view
                popoverController.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
                popoverController.permittedArrowDirections = []
            }

                self.present(alert, animated: true, completion: {
            })
        }

    }
    
    
    
    

    
    func Gallery_Action() {
        
        let alert = UIAlertController(title: nil, message: "Grant gallery permission access to ensure a personalized Audio playback experience.", preferredStyle: .alert)
        
            alert.addAction(UIAlertAction(title: "Okay", style: .default , handler:{ (UIAlertAction)in
                SettingNavigate.sharedInstance.settingsNavigate()
            }))

            alert.addAction(UIAlertAction(title: "Cancel", style: .destructive, handler:{ (UIAlertAction)in

            }))

        if let popoverController = alert.popoverPresentationController {
            popoverController.sourceView = self.view
            popoverController.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
            popoverController.permittedArrowDirections = []
        }
            self.present(alert, animated: true, completion: {
        })
    }
    
    
    @objc func MenuOpen_Action(_ sender: UIButton) {
        
        let alert = UIAlertController(title: self.ListName[sender.tag], message: nil, preferredStyle: .actionSheet)
        
        
            alert.addAction(UIAlertAction(title: "Play", style: .default , handler:{ (UIAlertAction)in
                App_Protocol.delegatePlayer?.PlaySelected(index: sender.tag, selectedItem: self.selectedItem, ListedSongInfo: self.ListedSongInfo)
            }))
        
            alert.addAction(UIAlertAction(title: "MP3 Cutter", style: .default , handler:{ (UIAlertAction)in
                App_Protocol.delegatePlayer?.resetPlayer()
                App_Protocol.delegatePlayer?.RemoveBottomPlayer()
               
                
                    DispatchQueue.main.async {
                        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "Mp3CutterVc") as! Mp3CutterVc
                            vc.musicURL = self.ListedSongInfo[sender.tag].SongURL
                            vc.fileName = self.ListedSongInfo[sender.tag].AudioTitle
                            vc.SelectedSongInfo = self.ListedSongInfo[sender.tag]
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
            }))
            
            alert.addAction(UIAlertAction(title: "Add to playlist", style: .default , handler:{ (UIAlertAction)in
//                if CoreDataModel.sharedInstance.AllPlayListName(entity: CDPlaylist).map({$0.name!}).count > 0 {
                
                
                    Xib_Support().AddPlayListXIBPreView(MainVu: self, Path: "\(self.ListedSongInfo[sender.tag].SongURL.path.components(separatedBy: "/Documents").count == 2 ?  self.ListedSongInfo[sender.tag].SongURL.path.components(separatedBy: "/Documents")[1]:self.ListedSongInfo[sender.tag].SongURL.description.components(separatedBy: "id=")[1])")
                
//                } else {
//                    self.view.makeToast("Create Playlist to add songs", duration: 2.0, position: .center)
//                }
            }))
        
//            if self.selectedItem == 0 {
        
                alert.addAction(UIAlertAction(title: PlayerLIstSupport.shared.CheckValue(self.Favorite,self.ListedSongInfo[sender.tag],self.selectedItem), style: .default , handler:{ (UIAlertAction)in
                    DispatchQueue.main.async {
                        PlayerLIstSupport.shared.DeleteFav(FileName: self.ListedSongInfo[sender.tag], AllFavSongs: self.Favorite, completion: {_ in
                            self.RefreshFavs()
                            if !self.SearchEnable || self.SearchTxt.text! == "" {
                                self.SwapAction(Index: self.selectedItem)
                            }
                        })
                    }
                }))
//            }
        
            alert.addAction(UIAlertAction(title: "Share", style: .default , handler:{ (UIAlertAction)in
                if self.ListedSongInfo[sender.tag].SongURL.path.contains("/Documents") {
                    self.LoaderVu.Load(sourceL: self, lodertxt: "File loading")
                    DispatchQueue.main.async {
                        self.sharedImage(sharedUrl: self.ListedSongInfo[sender.tag].SongURL)
                    }
                } else {
                    self.LoaderVu.Load(sourceL: self, lodertxt: "File loading")
                    FileManager.default.clearTmpDirectory()
                    GetSongFromLibraty.shared.export(SongInfo: self.ListedSongInfo[sender.tag]) { fileURL, error in
                        guard let fileURL = fileURL, error == nil else {
                            return
                        }
                        DispatchQueue.main.async {
                            self.sharedImage(sharedUrl: fileURL)
                        }
                    }
                }
            }))
        
        if self.selectedItem != 4 {
            if let player = Player.sharedInstance.player, let urlString:URL = Player.sharedInstance.urlOfCurrentlyPlayingInPlayer(player: player) {
                if urlString != self.ListedSongInfo[sender.tag].SongURL && player.timeControlStatus != .playing {
                    alert.addAction(UIAlertAction(title: "Delete", style: .default , handler:{ (UIAlertAction)in
                        self.showAlertButtonTapped(sender: sender.tag)
                    }))
                }
            } else {
                alert.addAction(UIAlertAction(title: "Delete", style: .default , handler:{ (UIAlertAction)in
                    self.showAlertButtonTapped(sender: sender.tag)
                }))
            }
        }
        
            alert.addAction(UIAlertAction(title: "Cancel", style: .destructive, handler:{ (UIAlertAction)in

            }))

        if let popoverController = alert.popoverPresentationController {
               popoverController.sourceView = self.view
               popoverController.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
               popoverController.permittedArrowDirections = []
        }
        
        self.present(alert, animated: true, completion: {
        })
    }
    
    
    
    
    func Popup_cutterList(Position:Int) {
        
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
                 
        
        if Cutterplayer.sharedInstance.player?.timeControlStatus == .playing && self.ListedSongInfo[Position].SongURL == Cutterplayer.sharedInstance.playerCurrentUrl(player: Cutterplayer.sharedInstance.player!)! {
        

            
            alert.addAction(UIAlertAction(title: "Stop", style: .default , handler:{ (UIAlertAction)in
                if Cutterplayer.sharedInstance.player?.timeControlStatus == .playing {
                    Cutterplayer.sharedInstance.player?.stop()
                    App_Protocol.delegatePlayer?.minimisePlayerAndReset()
                    App_Protocol.delegatePlayer?.RemoveBottomPlayer()
                }
                DispatchQueue.main.asyncAfter(deadline: .now()+0.3, execute: {
                    App_Protocol.delegateHomeFuncs?.reloadTable()
                })
            }))
            
            
            
        } else {
            alert.addAction(UIAlertAction(title: "Play", style: .default , handler:{ (UIAlertAction)in
                
                if Player.sharedInstance.player?.timeControlStatus == .playing {
                    Player.sharedInstance.player?.stop()
                }
                
                App_Protocol.delegatePlayer?.RemoveBottomPlayer()
                App_Protocol.delegatePlayer?.minimisePlayerAndReset()
                
                DispatchQueue.main.async {
                    Cutterplayer.sharedInstance.InitPlay(SongDetail: self.ListedSongInfo[Position])
                }
                DispatchQueue.main.asyncAfter(deadline: .now()+0.3, execute: {
                    App_Protocol.delegateHomeFuncs?.reloadTable()
                })
            }))
        }
             
        
        
            alert.addAction(UIAlertAction(title: "Edit", style: .default , handler:{ (UIAlertAction)in
                App_Protocol.delegatePlayer?.resetPlayer()
                App_Protocol.delegatePlayer?.RemoveBottomPlayer()
                Cutterplayer.sharedInstance.player?.stop()
                DispatchQueue.main.async {
                    let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "Mp3CutterVc") as! Mp3CutterVc
                        vc.musicURL = self.ListedSongInfo[Position].SongURL
                        vc.fileName = self.ListedSongInfo[Position].AudioTitle
                        vc.SelectedSongInfo = self.ListedSongInfo[Position]
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }))
        
        alert.addAction(UIAlertAction(title: "Delete", style: .default , handler:{ (UIAlertAction)in
            DispatchQueue.main.async {
                Player.sharedInstance.playerItem = nil
                Cutterplayer.sharedInstance.player?.stop()
                try! FileManager.default.removeItem(atPath: self.ListedSongInfo[Position].SongURL.path)
                self.ListName.remove(at: Position)
                self.ListedSongInfo.remove(at: Position)
                GetAllmp3CutSongs.GetAll()
                self.MusicTable.reloadData()
                DispatchQueue.main.async {
                    self.SwapAction(Index: self.selectedItem)
                }
            }
        }))
        
        
        
            alert.addAction(UIAlertAction(title: "Cancel", style: .destructive, handler:{ (UIAlertAction)in

            }))

        if let popoverController = alert.popoverPresentationController {
               popoverController.sourceView = self.view
               popoverController.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
               popoverController.permittedArrowDirections = []
        }
        
        self.present(alert, animated: true, completion: {
            
        })
    }
 
    
    
      func showAlertButtonTapped(sender: Int) {

            let alert = UIAlertController(title: "Are you sure ?", message: "Selected songs will be deleted permanently", preferredStyle: UIAlertController.Style.alert)

          alert.addAction(UIAlertAction(title: "Cancel", style: UIAlertAction.Style.default, handler: {_ in
              
            }))
          
            alert.addAction(UIAlertAction(title: "Delete", style: UIAlertAction.Style.destructive, handler: {_ in
                if  sender < self.ListName.count {
                    
                    var jhsf:Int = 0
                    switch self.selectedItem {
                    case 0:
                        jhsf = AllSongInfo.firstIndex{$0.AudioTitle == self.ListName[sender]}!
                    case 1:
                        jhsf = AllSongInfo.firstIndex{$0.Artist == self.ListName[sender]}!
                    default:
                        break
                    }
                    
                    
                    if FileManager.default.fileExists(atPath: AllSongInfo[jhsf].SongURL.path) {
                        try! FileManager.default.removeItem(atPath: AllSongInfo[jhsf].SongURL.path)
                        
                        CurrentPlaylist = CurrentPlaylist.filter { $0.SongURL != AllSongInfo[jhsf].SongURL }
                        
                        DispatchQueue.main.async {
                            self.ListedSongInfo.remove(at: sender)
                            DispatchQueue.main.async {
//                                nextUpdates
                                if let player: AVPlayer = Player.sharedInstance.player {
                                    let Url:URL = self.urlOfCurrentlyPlayingInPlayer(player: player)!
                                    if Url == AllSongInfo[jhsf].SongURL {
                                        Player.sharedInstance.player?.stop()
                                        
                                        DispatchQueue.main.asyncAfter(deadline: .now()+0.4, execute: {
                                            App_Protocol.delegatePlayer?.minimisePlayerAndReset()
                                            Player.sharedInstance.playerItem = nil
                                            App_Protocol.delegatePlayer?.RemoveBottomPlayer()
                                        })
                                    }
                                }
                                
                                CoreDataModel.sharedInstance.deleteURLItem(entity: CDAllPlayList, URLitem: AllSongInfo[jhsf].SongURL.path.components(separatedBy: "/Documents")[1])
                                
                                /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
                                
                                CoreDataModel.sharedInstance.deleteURLItem(entity: CDAllPlayList, URLitem: AllSongInfo[jhsf].SongURL.path.components(separatedBy: "/Documents")[1])
                                CoreDataModel.sharedInstance.deleteFavItem(entity: CDFavorite, songUrl: AllSongInfo[jhsf].SongURL.path.components(separatedBy: "/Documents")[1])
                                
                                /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
                                CurrentPlaylist = CurrentPlaylist.filter(){$0.AudioTitle != AllSongInfo[jhsf].AudioTitle}
                                AllSongInfo = AllSongInfo.filter(){$0.AudioTitle != AllSongInfo[jhsf].AudioTitle}
                                
                                if !self.SearchEnable || self.SearchTxt.text! == "" {
                                    self.SwapAction(Index: self.selectedItem)
                                } else {
                                    self.search_Call()
                                }
                                DispatchQueue.main.async {
                                    self.view.makeToast("Song Deleted", duration: 2.0, position: .center)
                                }
                            }
                        }
                    } else {
                        DispatchQueue.main.async {
                            GallaryDelete.shared.deleteMediaFromGallery(identifier: "")
                            self.view.makeToast("Gallery File cannot delete", duration: 2.0, position: .center)
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        self.view.makeToast("Try Later", duration: 2.0, position: .center)
                    }
                }

            }))

            // show the alert
            self.present(alert, animated: true, completion: nil)
        }
    
    
    
    
    func urlOfCurrentlyPlayingInPlayer(player : AVPlayer) -> URL? {
        return ((player.currentItem?.asset) as? AVURLAsset)?.url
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
            FileManager.default.clearTmpDirectory()
        }
    }
    
    
    
    
    
    func Mp3List(Intex:Int) {
        DispatchQueue.main.async {
            self.selectedItem = Intex
            self.TitleCollection.reloadData()
            let indexPath = IndexPath(row: Intex, section: 0)
            self.TitleCollection.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        }
    }
    
 
    
}





@available(iOS 13.4, *)
extension HomeViewController {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return titles.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
          return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
      }


    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 200, height: 40)
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        self.MyLibraryCell = (self.TitleCollection.dequeueReusableCell(withReuseIdentifier: "MyLibraryCell", for: indexPath) as! MyLibraryCollectionViewCell)
        
        
        if selectedItem == indexPath.row {
            self.MyLibraryCell.TitleView.backgroundColor = PrimaryColor
        } else {
            self.MyLibraryCell.TitleView.backgroundColor = UIColor.clear
        }
        
        self.MyLibraryCell.TitleView.layer.cornerRadius = self.MyLibraryCell.TitleView.frame.height/2
        self.MyLibraryCell.TitleLbl.textColor = UIColor.white
        
        self.MyLibraryCell.TitleLbl.text = self.titles[indexPath.row]
        return self.MyLibraryCell!
    }

 


    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if self.selectedItem == 4 {
            Cutterplayer.sharedInstance.player?.stop()
        }
        
        self.selectedItem = indexPath.row
        self.TitleCollection.reloadData()
        self.SwapAction(Index: self.selectedItem)
        
        if PaymentHistory.sharedInstance.paymentInfo() {
            ClickBasis.shared.Click_Monitor()
        } else {
            UserDefaults.standard.setValue(0, forKey: "ClickCount")
        }
    }

    
    
    func SwapAction(Index:Int) {
        self.Nofolder.isHidden = true
        self.Mp3Btn.isHidden = true
        
        print("Index :",Index)
        
        DispatchQueue.main.async {
            switch Index {
            case 0:
                self.ListedSongInfo = AllSongInfo.sorted(by: {$0.AudioTitle < $1.AudioTitle })
                self.ListName = self.ListedSongInfo.map({$0.AudioTitle})
            case 1:
                self.ListedSongInfo = AllSongInfo.sorted(by: {$0.Artist < $1.Artist })
                self.ListName = self.ListedSongInfo.map({$0.Artist})
            case 2:
                self.ListedSongInfo =  AllSongInfo.sorted(by: {$0.AlbumName < $1.AlbumName })
                self.ListName = self.ListedSongInfo.map({$0.AlbumName})
            case 3:
                DispatchQueue.main.async {
                    self.InitFolder()
                    self.ListName = self.Folder_Count.map({$0.components(separatedBy: "**")[0]})
                    self.Nofolder.isHidden = (self.ListName.count != 0)
                    self.Nofolder.text = "No folder found"
                }
            case 4:
                    self.ListedSongInfo =  AllCutSongInfo.sorted(by: {$0.AudioTitle < $1.AudioTitle })
                    self.ListName = self.ListedSongInfo.map({$0.AudioTitle})
                    self.Nofolder.isHidden = (self.ListName.count != 0)
                    self.Nofolder.text = "No cut audio found"
                    self.Mp3Btn.isHidden = (self.ListName.count != 0)
                
            default:
                break
            }
        
            self.MusicTable.reloadData()
        }
    }
    
    
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        DispatchQueue.main.async {
            self.CollectAllSongs(URLs: urls, intex: 0)
            controller.dismiss(animated: false)
        }
    }
    
    
    
    func CollectAllSongs(URLs:[URL], intex:Int) {
        if intex < URLs.count {
            let task = URLSession.shared.dataTask(with: URLs[intex]) { first,_,error in
                
                if ALLAUDIOFORMAT.contains(".\(URLs[intex].pathExtension)") {
                    if error != nil {
                        print("Error : ",error!.localizedDescription as String)
                    } else {
                        try! self.saveFile(with: URLs[intex].lastPathComponent, videoData: first!, intex: intex, urlCount: URLs)
                    }
                } else {
                    DispatchQueue.main.async {
                        self.view.makeToast("This is not audio file", duration: 2.0, position: .center)
                    }
                }
            }
            task.resume()
        }
    }
    
    
    

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentAt url: URL) {
        controller.dismiss(animated: false)
    }
    
    
    
    
    func saveFile(with name: String, videoData:Data, intex:Int, urlCount:[URL]) throws {
        
        let fileManager = FileManager.default
        let documentDirectory = try fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
        let fileURL = documentDirectory.appendingPathComponent("Downloads/\(name)")
        try videoData.write(to: fileURL)
        let PlayerDuration = Player.sharedInstance.playinfo(Url: fileURL)
        
        
        if PlayerDuration.Duration != "00:00" {
            DispatchQueue.main.async {
                // ===== BUG 2 FIX: Re-importing same song shows wrong message =====
                // OLD BUGGY CODE - Always showed "Imported successfully" even for duplicates:
                // if AllSongInfo.map({$0.SongURL}).contains(fileURL) {
                //     self.view.makeToast("Song Already imported", duration: 2.0, position: .center)
                // } else {
                //     AllSongInfo.append(PlayerDuration)
                // }
                // if intex >= urlCount.count-1 {
                //     self.initVideos()
                //     self.view.makeToast("Imported successfully", duration: 2.0, position: .center)
                // } else {
                //     self.CollectAllSongs(URLs: urlCount, intex: intex+1)
                // }
                //
                // NEW FIXED CODE - Track duplicates and show appropriate message:
                var isDuplicate = false
                if AllSongInfo.map({$0.SongURL}).contains(fileURL) {
                    self.view.makeToast("Song already exists", duration: 2.0, position: .center)
                    isDuplicate = true
                } else {
                    AllSongInfo.append(PlayerDuration)
                }
                
                if intex >= urlCount.count-1 {
                    self.initVideos()
                    // Only show success message if at least one song was imported (not all duplicates)
                    if !isDuplicate {
                        self.view.makeToast("Imported successfully", duration: 2.0, position: .center)
                    }
                } else {
                    self.CollectAllSongs(URLs: urlCount, intex: intex+1)
                }
            }
        } else {
            DispatchQueue.main.async {
                self.view.makeToast("Invalid file", duration: 2.0, position: .center)
            }
        }
        
    }


    
    
    
    
    func DownFolderExistOrNot() {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let documentsDirectory = paths[0]
        let docURL = URL(string: documentsDirectory)!
        let dataPath = docURL.appendingPathComponent("Downloads")
        if !FileManager.default.fileExists(atPath: dataPath.path) {
            do {
                try FileManager.default.createDirectory(atPath: dataPath.path, withIntermediateDirectories: true, attributes: nil)
            } catch {
                print(error.localizedDescription)
            }
        }
    }
  
    

}




////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////



extension HomeViewController: UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return 60
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if self.selectedItem == 3 {
            return self.Folder_Count.count
        } else {
            return self.ListName.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        self.MusicCell = (self.MusicTable.dequeueReusableCell(withIdentifier: "Music") as! MusicTableViewCell?)
        if indexPath.row < ListName.count {
            self.MusicCell!.SongsLbl.text =  ListName[indexPath.row]
            // Crashes Marked
            
            if self.selectedItem == 3 && self.Folder_Count.count > indexPath.row {
                self.MusicCell!.SongsSubLbl.text = "\(self.Folder_Count[indexPath.row].components(separatedBy: "**")[1]) Songs"
            } else {
                if indexPath.row < ListedSongInfo.count {
                    self.MusicCell!.SongsSubLbl.text = ListedSongInfo[indexPath.row].Contributor
                }
            }
                     
            
            for sView in self.MusicCell!.SongImage.subviews {
                sView.removeFromSuperview()
            }
            
            
            if indexPath.row < ListedSongInfo.count{
                if UserDefaults.standard.string(forKey: "lastPlayedSongs") == ListedSongInfo[indexPath.row].SongURL.ValidateUrl() {
                    let Image:UIImageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
                    Image.image = UIImage(named: "waveimg")
                    ImageTint.sharedInstance.imageTintcolorMethod(img: Image, colorVu: PrimaryColor)
                    Image.backgroundColor = UIColor.black.withAlphaComponent(0.5)
                    self.MusicCell!.SongImage.addSubview(Image)
                } else {
                    for sView in self.MusicCell!.SongImage.subviews {
                        sView.removeFromSuperview()
                    }
                }
            }
            
            
                if let player = Player.sharedInstance.player {
                    if player.timeControlStatus == .playing && indexPath.row < ListedSongInfo.count {
                        if player.urlOfCurrentlyPlayingInPlayer() == ListedSongInfo[indexPath.row].SongURL {
                            let imageFrame = CGRect(x: 0, y: 0, width: 50, height: 50)
                            if let confettiImageView = UIImageView.fromGif(frame: imageFrame, resourceName: "wave") {
                                self.MusicCell!.SongImage.addSubview(confettiImageView)
                                confettiImageView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
                                confettiImageView.startAnimating()
                                UserDefaults.standard.setValue(ListedSongInfo[indexPath.row].SongURL.ValidateUrl(), forKey: "lastPlayedSongs")
                            }
                        } else {
                            for sView in self.MusicCell!.SongImage.subviews {
                                sView.removeFromSuperview()
                            }
                        }
                    }
                }
            
            if let player = Cutterplayer.sharedInstance.player {
                if player.timeControlStatus == .playing {
                    if player.urlOfCurrentlyPlayingInPlayer() == ListedSongInfo[indexPath.row].SongURL {
                        let imageFrame = CGRect(x: 0, y: 0, width: 50, height: 50)
                        if let confettiImageView = UIImageView.fromGif(frame: imageFrame, resourceName: "wave") {
                            self.MusicCell!.SongImage.addSubview(confettiImageView)
                            confettiImageView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
                            confettiImageView.startAnimating()
                        }
                    }
                } else {
    //                for sView in self.MusicCell!.SongImage.subviews {
    //                    sView.removeFromSuperview()
    //                }
                }
            }
            

            if self.selectedItem != 3 {
                self.MusicCell!.SongTime.text = "\(ListedSongInfo[indexPath.row].Duration)"
                self.MusicCell!.SongImage.image = ListedSongInfo[indexPath.row].artwork
            } else {
                self.MusicCell!.SongTime.text = ""
            }
            
            
            self.MusicCell!.MusicImage.image = UIImage(named: "folder")
            self.MusicCell!.SongImage.isHidden = self.selectedItem == 3
            self.MusicCell!.MenuBtnImg.isHidden = (self.selectedItem == 3 || self.selectedItem == 4)
            self.MusicCell!.MenuBtn.isHidden = (self.selectedItem == 3 || self.selectedItem == 4)
            
            self.MusicCell!.MenuBtn.tag = indexPath.row
            self.MusicCell!.MenuBtn.addTarget(self, action: #selector(MenuOpen_Action), for: .touchUpInside)
             
        }
        
        return self.MusicCell!
        
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        switch self.selectedItem {
            
        case 3:
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "FolderSongsViewController") as! FolderSongsViewController
                vc.SongsTitle = Folder_Count[indexPath.row].components(separatedBy: "**")[0]
                vc.FolderUrl = Folder_Count[indexPath.row].components(separatedBy: "**")[2]
              self.navigationController?.pushViewController(vc, animated: true)
        case 4:
            self.Popup_cutterList(Position:indexPath.row)
        default:
            Cutterplayer.sharedInstance.player?.stop()
            App_Protocol.delegatePlayer?.PlaySelected(index: indexPath.row, selectedItem: self.selectedItem, ListedSongInfo: ListedSongInfo)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now()+0.4, execute: {
            self.MusicTable.reloadData()
        })
    }
    
    
    func reloadTable() {
        DispatchQueue.main.asyncAfter(deadline: .now()+0.4, execute: {
            self.MusicTable.reloadRows(at: self.MusicTable.indexPathsForVisibleRows!, with: .none)
        })
      }
      
    
    
    func getDocumentsDirectory() -> NSString {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let documentsDirectory = paths[0]
        return documentsDirectory as NSString
    }
    
    
    func getDocccumentsDirectory() {
        App_Protocol.delegatePlayer?.minimisePlayer()
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SongselectVC") as! SongselectVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    
 
}



extension HomeViewController: UITextFieldDelegate {

      func textFieldShouldReturn(_ textField: UITextField) -> Bool {
          self.search_Call()
          
          if self.ListName.count <= 0 {
              DispatchQueue.main.async {
                  self.view.makeToast("No song found", duration: 2.0, position: .center)
              }
          }
          
          return true;
      }
    
    
    func textFieldDidChangeSelection(_ textField: UITextField) {
        self.CloseIcon.isHidden = self.SearchTxt.text == ""
        self.CloseBtn.isHidden = self.SearchTxt.text == ""
    }
    
    
    
    @IBAction func clearSearch_Action(_ sender: Any) {
        self.SearchTxt.text = ""
        self.CloseIcon.isHidden = true
        self.CloseBtn.isHidden = true
        self.search_Call()
    }
    
    
    
    
    
    
    func search_Call() {
        
        
        if self.SearchTxt.text! == "" {
            self.SearchEnable = false
            self.SwapAction(Index: self.selectedItem)
        } else {
            self.SearchEnable = true
            
            switch self.selectedItem {
            case 0:
                self.ListedSongInfo = AllSongInfo.filter {$0.AudioTitle.localizedCaseInsensitiveContains("\(self.SearchTxt.text!)")}
                self.ListName = self.ListedSongInfo.map({$0.AudioTitle})
            case 1:
                self.ListedSongInfo = AllSongInfo.filter {$0.Artist.localizedCaseInsensitiveContains("\(self.SearchTxt.text!)")}
                self.ListName = self.ListedSongInfo.map({$0.Artist})
            case 2:
                self.ListedSongInfo =  AllSongInfo.filter {$0.AlbumName.localizedCaseInsensitiveContains("\(self.SearchTxt.text!)")}
                self.ListName = self.ListedSongInfo.map({$0.AlbumName})
            case 3:
                let allfolders  = Folder_Count.filter {$0.localizedCaseInsensitiveContains("\(self.SearchTxt.text!)")}
                self.ListName = allfolders.map({$0.components(separatedBy: "**")[0]})
            case 5:
                let Allsongs =  self.FilteredFav.filter {$0.AudioTitle.localizedCaseInsensitiveContains("\(self.SearchTxt.text!)")}
                self.ListName = Allsongs.map({$0.AudioTitle})
            default:
                break
            }
        }
        
        
        
        DispatchQueue.main.async {
            self.MusicTable.reloadData()
        }
        
        self.SearchTxt.resignFirstResponder()
        
    }
    
    // MARK: - Helper Methods to Hide/Show Player and Banner Ads
    
    func findPlayerMainViewController() -> PlayerMainViewController? {
        // Find PlayerMainViewController in the view hierarchy
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            for window in windowScene.windows {
                if let navController = window.rootViewController as? UINavigationController {
                    // Search through all view controllers in navigation stack
                    for viewController in navController.viewControllers {
                        if let playerVC = viewController as? PlayerMainViewController {
                            return playerVC
                        }
                    }
                    
                    // Also check child view controllers recursively
                    func findInChildren(_ vc: UIViewController) -> PlayerMainViewController? {
                        if let playerVC = vc as? PlayerMainViewController {
                            return playerVC
                        }
                        for child in vc.children {
                            if let found = findInChildren(child) {
                                return found
                            }
                        }
                        return nil
                    }
                    
                    if let topVC = navController.topViewController {
                        if let found = findInChildren(topVC) {
                            return found
                        }
                    }
                } else if let playerVC = window.rootViewController as? PlayerMainViewController {
                    return playerVC
                }
            }
        }
        return nil
    }
    
    func hidePlayerAndBannerAds() {
        // Find PlayerMainViewController and hide player and banner ads
        if let playerVC = findPlayerMainViewController() {
            DispatchQueue.main.async {
                playerVC.PlayerVu.isHidden = true
                playerVC.AdFrame.isHidden = true
                playerVC.AdDivider.isHidden = true
            }
        }
    }
    
    func showPlayerAndBannerAds() {
        // Find PlayerMainViewController and show player and banner ads
        if let playerVC = findPlayerMainViewController() {
            DispatchQueue.main.async {
                playerVC.PlayerVu.isHidden = false
                
                // Check if player is currently playing to determine AdFrame position
                let isPlaying = Player.sharedInstance.player?.timeControlStatus == .playing
                let hasSong = !playerVC.PlayerVu.SongName.text!.isEmpty
                
                // Show AdFrame only if user doesn't have premium AND has internet connection
                // This matches the logic in playVu() and MaximisePlayer()
                if NetworkManager.sharedInstance.isConnectedToInternet() && PaymentHistory.sharedInstance.paymentInfo() {
                    // User doesn't have premium, show ads
                    playerVC.AdFrame.isHidden = false
                    playerVC.AdDivider.isHidden = false
                    
                    // Restore AdFrame position based on player state (matches playVu/MaximisePlayer logic)
                    if isPlaying || hasSong {
                        // Player is playing or has a song, position AdFrame above player
                        playerVC.AdFrame.transform = CGAffineTransform(translationX: 0, y: -60)
                        playerVC.AdDivider.transform = CGAffineTransform(translationX: 0, y: -60)
                    } else {
                        // Player is minimized, position AdFrame at bottom
                        playerVC.AdFrame.transform = CGAffineTransform(translationX: 0, y: 164)
                        playerVC.AdDivider.transform = CGAffineTransform(translationX: 0, y: 164)
                    }
                    
                    // Ensure the banner ad is still loaded and visible
                    // Check if AdFrame has subviews (banner ad), if not or if empty, reload it
                    if playerVC.AdFrame.subviews.isEmpty {
                        // Banner ad view is missing, reload it
                        GoogleBannerAD.shared.SourceVC = playerVC
                        let bannerView = GoogleBannerAD.shared.InitBanner(width: playerVC.view.frame.width, height: playerVC.AdFrame.frame.height)
                        playerVC.AdFrame.addSubview(bannerView)
                        GoogleBannerAD.shared.loadAd()
                    } else {
                        // Banner ad view exists, reload the ad to ensure it's fresh and visible
                        GoogleBannerAD.shared.loadAd()
                    }
                } else {
                    // User has premium or no internet, hide ads
                    playerVC.AdFrame.isHidden = true
                    playerVC.AdDivider.isHidden = true
                }
            }
        }
    }
}

// MARK: - Custom IAP Hosting Controller

class IAPHostingController<Content: View>: UIHostingController<Content> {
    var onDismiss: (() -> Void)?
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isBeingDismissed {
            onDismiss?()
        }
    }
}
