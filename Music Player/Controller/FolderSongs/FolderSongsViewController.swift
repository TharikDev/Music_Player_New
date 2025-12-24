//
//  FolderSongsViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 06/11/23.
//

import UIKit
import MediaPlayer

class FolderSongsViewController: UIViewController, FolderProtocol {
    
    @IBOutlet var MusicTable: UITableView!
    @IBOutlet var FolderTitle: UILabel!
    @IBOutlet var AddBtn: UIButton!
    @IBOutlet var NosongsLbl: UILabel!
    @IBOutlet var SongSegment: UISegmentedControl!
    @IBOutlet var SortImg: UIImageView!
    @IBOutlet var DeleteSheld: UIView!
    
    
    
    
    var PlayerSubVu: Playerview!
    let noCloudPre = MPMediaPropertyPredicate(value: NSNumber(booleanLiteral: false),
                                                  forProperty: MPMediaItemPropertyIsCloudItem)
    var MusicCell: MusicTableViewCell?
    
    var AddEnable:Bool = true
    var FavEnable:Bool = false
    var SongsTitle:String = ""
    var FolderUrl:String = ""
    
    var AllSong:[SongInfo] = []
    var AllFolderUrl:[URL] = []
    var ListName:[String] = []
    var Favorite: [String] = []
    
    
    var AscendingEnable:Bool = true
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.AddBtn.isHidden = AddEnable
        App_Protocol.delegateFolder = self
        
        self.SongSegment.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .selected)
        self.SongSegment.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .normal)
        self.SongSegment.selectedSegmentTintColor = PrimaryColor
        
        
        if FavEnable {
            self.RefreshFavs()
            self.MusicTable.reloadData()
        }
         
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.9)
//        Xib_Support().BGImageView_PopupXIBVu(MainVu: self.view)
    }
    
    override func viewDidAppear(_ animated: Bool) {
            UIView.animate(withDuration: 0.2, animations: {
                self.view.backgroundColor = UIColor.clear
            })
                    
        }
    
    
    func RefreshFavs() {
        if self.Favorite.count >= 0 {
            self.AllSong = AllSongInfo.filter({Favorite.contains($0.SongURL.path.components(separatedBy: "/Documents").count == 2 ?  $0.SongURL.path.components(separatedBy: "/Documents")[1]:$0.SongURL.description.components(separatedBy: "id=")[1])})
        }
        self.AlertTxt()
         
    }

    
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.FolderTitle.text = self.SongsTitle
        if !self.FavEnable {
            self.SongsReload()
            AllSong = AllSong.sorted(by: {$0.AudioTitle < $1.AudioTitle })
        }
    }
    
    
    func FavSongsReload() {
        if self.FolderTitle.text == "Favourite Songs" {
            self.AllSong.removeAll()
            DispatchQueue.main.async {
                self.Favorite = CoreDataModel.sharedInstance.FavSongList(entity: CDFavorite)
                self.RefreshFavs()
                self.AllSong = self.AllSong.sorted(by: {$0.AudioTitle < $1.AudioTitle })
                self.MusicTable.reloadData()
            }
        }
    }
        
    
    
    func SongsReload() {
        
        self.LoadPlaysongInPlist(completion: {_,_ in
            self.AllSong = self.AllSong.sorted(by: {$0.AudioTitle < $1.AudioTitle })
            
            self.ListName = self.AllSong.map({$0.AudioTitle})
            
            if FolderName == self.FolderTitle.text! {
                CurrentPlaylist = self.AllSong
            }
            self.AlertTxt()
            self.MusicTable.reloadData()
            
        })
    }
    
    func AlertTxt() {
        self.NosongsLbl.isHidden = (self.AllSong.count != 0)
        if self.FavEnable {
            self.NosongsLbl.text = "No song added as Favourite"
        } else if !self.FavEnable && self.AddEnable {
            self.NosongsLbl.text = "No song in this Folder"
        } else {
            self.NosongsLbl.text = "No Songs added.\nTap the '+' icon to add to this playlist"
        }
    }
    
    
    func LoadPlaysongInPlist( completion:@escaping (_ results:Bool, _ error:Error?) -> ()) {
        self.AllFolderUrl = []
        self.AllSong = []
        
        
        if SongsTitle == "Favourite Songs" {
            self.RefreshFavs()
        } else {
            
            let documentDirectoryPath:String = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
            
            DispatchQueue.main.async {
                if self.FolderUrl == "" {
                    for item in CoreDataModel.sharedInstance.SongList(entity: CDAllPlayList, listName: self.SongsTitle) {
                        if item.contains("/") {
                            self.AllFolderUrl.append(URL(fileURLWithPath: documentDirectoryPath+item))
                        } else {
                            let itemUrl = self.getSongItem(persistantID: item)!.value(forProperty: MPMediaItemPropertyAssetURL) as! URL
                            self.AllFolderUrl.append(itemUrl)
                        }
                    }
                } else {
                    self.AllFolderUrl = FileFolderManage.getSignatureListUrl(FolderNAme: self.FolderUrl)
                }
                
                for item in self.AllFolderUrl {
                   self.AllSong.append(Player.sharedInstance.playinfo(Url: item))
                    if self.AllSong[self.AllSong.count-1].AudioTitle == "" {
                        CoreDataModel.sharedInstance.deleteURLItem(entity: CDAllPlayList, URLitem: self.AllSong[self.AllSong.count-1].SongURL.path.components(separatedBy: "/Documents")[1])
                    }
                }
                
                completion(true, nil)
            }
            
        }
        
        
    }
    
    
    
    func getSongItem(persistantID: String) -> MPMediaItem?{
            let songQuery = MPMediaQuery.songs()
            songQuery.addFilterPredicate(noCloudPre)
            songQuery.addFilterPredicate(MPMediaPropertyPredicate(value: persistantID,
                                        forProperty: MPMediaItemPropertyPersistentID,
                                        comparisonType: MPMediaPredicateComparison.equalTo))
            return songQuery.items?[0]
        }

    
    
    
    @IBAction func Sort(_ sender: Any) {
        self.SortImg.image = AscendingEnable ? UIImage(named: "order_D"):UIImage(named: "order_I")
        AscendingEnable.toggle()
        self.SwapAction(Index: self.SongSegment.selectedSegmentIndex)
    }
    
    
    @IBAction func SortList(_ sender: UISegmentedControl) {
        self.SwapAction(Index: sender.selectedSegmentIndex)
    }
    
    
    func SwapAction(Index:Int) {
        switch Index {
        case 0:
            AllSong = AscendingEnable ? AllSong.sorted(by: {$0.AudioTitle < $1.AudioTitle }):AllSong.sorted(by: {$0.AudioTitle > $1.AudioTitle })
        case 1:
            AllSong =  AscendingEnable ? AllSong.sorted(by: {$0.AlbumName < $1.AlbumName }) : AllSong.sorted(by: {$0.AlbumName > $1.AlbumName })
        case 2:
            AllSong = AscendingEnable ? AllSong.sorted(by: {$0.Artist < $1.Artist }) : AllSong.sorted(by: {$0.Artist > $1.Artist })
        case 3:
            AllSong = AscendingEnable ? AllSong.sorted(by: {$0.Author < $1.Author }) : AllSong.sorted(by: {$0.Author > $1.Author })
        default:
            break
        }
        
        DispatchQueue.main.async {
            self.MusicTable.reloadData()
        }
    }
    
    
    
    
    @IBAction func AddMore_Action(_ sender: Any) {
         
        if AllSongInfo.count > 0 {
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayListSongs") as! PlayListSongs
                vc.PlaylistName = self.FolderTitle.text!
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            DispatchQueue.main.async {
                (UIApplication.shared.keyWindow?.rootViewController)!.view.makeToast("No songs found", duration: 2.0, position: .bottom)
            }
        }
        
    }
    
    
    @IBAction func Back(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    
    func ReloadTable(Enable:Bool) {
        DispatchQueue.main.async {
            self.DeleteSheld.isHidden = Enable
            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
                self.DeleteSheld.isHidden = true
            }
        }
    }
    
            
    
    @objc func MenuOpen_Action(_ sender: UIButton) {
    
        self.ReloadTable(Enable:false)
        
        let FaveTitle = PlayerLIstSupport.shared.FolderCheckValue(self.Favorite,self.AllSong[sender.tag].AudioTitle)
        
        let alert = UIAlertController(title: self.AllSong[sender.tag].AudioTitle, message: nil, preferredStyle: .actionSheet)
       
        alert.addAction(UIAlertAction(title: "Play", style: .default , handler:{ (UIAlertAction)in
            self.ReloadTable(Enable:true)
            App_Protocol.delegatePlayer?.PlaySelected(index: sender.tag, selectedItem: 4, ListedSongInfo: self.AllSong)
        }))
        
        alert.addAction(UIAlertAction(title: AddEnable ? "Add to playlist":"Remove from playlist", style: .default , handler:{ (UIAlertAction)in
            
            let Path = "\(self.AllSong[sender.tag].SongURL.path.components(separatedBy: "/Documents").count == 2 ?  self.AllSong[sender.tag].SongURL.path.components(separatedBy: "/Documents")[1]:self.AllSong[sender.tag].SongURL.description.components(separatedBy: "id=")[1])"
            
            if self.AddEnable {
                if CoreDataModel.sharedInstance.AllPlayListName(entity: CDPlaylist).map({$0.name!}).count > 0 {
                    Xib_Support().AddPlayListXIBPreView(MainVu: self, Path: Path)
                } else {
                    DispatchQueue.main.async {
                        self.view.makeToast("Create Playlist to add songs", duration: 2.0, position: .center)
                    }
                }
                self.ReloadTable(Enable:true)
                
            } else {
                DispatchQueue.main.async {
                    CoreDataModel.sharedInstance.DeletePlayListSongs(CDAllPlayList, listName: self.FolderTitle.text!, songUrl: Path)
                    self.SongsReload()
                    self.ReloadTable(Enable:true)
                }
            }
        }))
        
        alert.addAction(UIAlertAction(title: FaveTitle, style: .default , handler:{ (UIAlertAction)in
            DispatchQueue.main.async {
                
                PlayerLIstSupport.shared.SaveMultiFav(AllFavSongs: [self.AllSong[sender.tag]], addRemoves: FaveTitle == "Remove from Favourites", completion: {Result in
                    DispatchQueue.main.async {
                        self.Favorite = CoreDataModel.sharedInstance.FavSongList(entity: CDFavorite)
                        if self.FavEnable {
                            self.RefreshFavs()
                        }
                        
                        if FaveTitle == "Remove from Favourites" {
                            self.view.makeToast("Favourite removed successfully", duration: 2.0, position: .center)
                        } else {
                            self.view.makeToast("Favourite added successfully", duration: 2.0, position: .center)
                        }
                        self.MusicTable.reloadData()
                        self.ReloadTable(Enable:true)
                    }
                })
                
            }
        }))
        
        
        alert.addAction(UIAlertAction(title: "Share", style: .default , handler:{ (UIAlertAction)in
            if self.AllSong[sender.tag].SongURL.path.contains("/Documents") {
                PlayerLIstSupport.shared.sharedImage(sharedUrl: self.AllSong[sender.tag].SongURL, viewcontroller: self)
            } else {
                FileManager.default.clearTmpDirectory()
                GetSongFromLibraty.shared.export(SongInfo: self.AllSong[sender.tag]) { fileURL, error in
                    guard let fileURL = fileURL, error == nil else {
                        return
                    }
                    DispatchQueue.main.async {
                        PlayerLIstSupport.shared.sharedImage(sharedUrl: fileURL, viewcontroller: self)
                    }
                }
            }
            self.ReloadTable(Enable:true)
        }))
        
        
        
        if AddEnable && !FavEnable {
            alert.addAction(UIAlertAction(title: "Delete", style: .default , handler:{ (UIAlertAction)in
                if FileManager.default.fileExists(atPath: self.AllSong[sender.tag].SongURL.path) {
                    try! FileManager.default.removeItem(atPath: self.AllSong[sender.tag].SongURL.path)
                    DispatchQueue.main.async {
                        if let player: AVPlayer = Player.sharedInstance.player {
                            let Url:URL = PlayerLIstSupport.shared.urlOfCurrentlyPlayingInPlayer(player: player)!
                            if Url == self.AllSong[sender.tag].SongURL {
                                App_Protocol.delegatePlayer?.resetPlayer()
                            }
                        }
                        
                        CoreDataModel.sharedInstance.deleteURLItem(entity: CDAllPlayList, URLitem: self.AllSong[sender.tag].SongURL.path.components(separatedBy: "/Documents")[1])
                        
                        ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
                        ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
                        
                        CoreDataModel.sharedInstance.deleteURLItem(entity: CDAllPlayList, URLitem: self.AllSong[sender.tag].SongURL.path.components(separatedBy: "/Documents")[1])
                        CoreDataModel.sharedInstance.deleteFavItem(entity: CDFavorite, songUrl: self.AllSong[sender.tag].SongURL.path.components(separatedBy: "/Documents")[1])
                        
                        ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
                        ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
                        
                        CurrentPlaylist = CurrentPlaylist.filter(){$0.AudioTitle != self.AllSong[sender.tag].AudioTitle}
                        AllSongInfo = AllSongInfo.filter(){$0.AudioTitle != self.AllSong[sender.tag].AudioTitle}
                       self.view.makeToast("Song Deleted", duration: 2.0, position: .center)
                      self.AllSong.remove(at: sender.tag)
                        self.MusicTable.reloadData()
                        
                        self.ReloadTable(Enable:true)
                    }
                } else {
                    DispatchQueue.main.async {
                        self.view.makeToast("Gallery File cannot delete", duration: 2.0, position: .center)
                        self.ReloadTable(Enable:true)
                    }
                }
            }))
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .destructive, handler:{ (UIAlertAction)in
            self.ReloadTable(Enable:true)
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



extension FolderSongsViewController: UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.AllSong.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
          self.MusicCell = (self.MusicTable.dequeueReusableCell(withIdentifier: "Music") as! MusicTableViewCell?)
          
            self.MusicCell!.SongsLbl.text =  self.FilteredTxt(SongInfo: AllSong[indexPath.row])  //self.AllSong[indexPath.row].AudioTitle
            self.MusicCell!.SongsSubLbl.text = "\(self.AllSong[indexPath.row].Duration)  \(self.AllSong[indexPath.row].Contributor)"
            self.MusicCell!.MenuBtn.tag = indexPath.row
            self.MusicCell!.MenuBtn.addTarget(self, action: #selector(MenuOpen_Action), for: .touchUpInside)
            self.MusicCell!.SongImage.image = self.AllSong[indexPath.row].artwork
        
          return self.MusicCell!
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        FolderName = self.AddEnable ? "":self.FolderTitle.text!
        App_Protocol.delegatePlayer?.PlaySelected(index: indexPath.row, selectedItem: 4, ListedSongInfo: self.AllSong)
    }
    
    
 
    
    func FilteredTxt(SongInfo:SongInfo) -> String {
            var result = ""
            
            switch SongSegment.selectedSegmentIndex {
            case 0:
                result = SongInfo.AudioTitle
            case 1:
                result = SongInfo.AlbumName
            case 2:
                result = SongInfo.Artist
            case 3:
                result = SongInfo.Author
            default:
                break
            }
            
            return result
        }

    
    
}
