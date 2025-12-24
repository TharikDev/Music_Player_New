//
//  PlayListViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 19/01/24.
//

import UIKit
import MediaPlayer

class PlayListViewController: UIViewController {

    @IBOutlet var PlayListTable: UITableView!
    @IBOutlet var SearchTxt: UITextField!
    
    @IBOutlet var CloseIcon: UIImageView!
    @IBOutlet var CloseBtn: UIButton!
    @IBOutlet var DeleteSheld: UIView!


    var MusicCell: MusicTableViewCell?
    var PlayLists:[AllPlayList] = []
    
    var FilteredPlayLists:[PlaylistName] = []
    var PlaylistName:[PlaylistName] = []
    
    var SongCount:[Int] = []
    let documentDirectoryPath:String = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
    var PlaylistFirstSong:[UIImage] = []
    var Favorite: [String] = []
    var FavImage: UIImage = UIImage(named: "favourite")!
    let noCloudPre = MPMediaPropertyPredicate(value: NSNumber(booleanLiteral: false),
                                                  forProperty: MPMediaItemPropertyIsCloudItem)
    
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        self.InitPlayList()
        self.SearchTxt.delegate = self
        
        // ===== BUG 5 FIX: Playlist search placeholder text =====
        // OLD BUGGY CODE - No placeholder or generic "Search":
        // (No placeholder was set programmatically, was defined in storyboard)
        //
        // NEW FIXED CODE - Set specific placeholder:
        self.SearchTxt.placeholder = "Search playlist"
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.9)
//        Xib_Support().BGImageView_PopupXIBVu(MainVu: self.view)
    }
    
    override func viewDidAppear(_ animated: Bool) {
            UIView.animate(withDuration: 0.2, animations: {
                self.view.backgroundColor = UIColor.clear
            })
                    
        }
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.Favorite = CoreDataModel.sharedInstance.FavSongList(entity: CDFavorite)
        self.InitList()
    }
    
    

    func InitList() {
        self.PlaylistName = CoreDataModel.sharedInstance.AllPlayListName(entity: CDPlaylist).sorted(by: {$0.name! < $1.name! })
        let SongUrls = CoreDataModel.sharedInstance.AllSongSCount(entity: CDAllPlayList)
        
        self.FilteredPlayLists = self.PlaylistName
        
        self.PlaylistFirstSong.removeAll()
        self.LoadPlaysongInPlist(completion: {_,_ in
            if self.Favorite.count > 0 {
                
                let AllSong = AllSongInfo.filter({self.Favorite[0].contains($0.SongURL.path.components(separatedBy: "/Documents").count == 2 ?  $0.SongURL.path.components(separatedBy: "/Documents")[1]:$0.SongURL.description.components(separatedBy: "id=")[1])})
                    
                if AllSong.count > 0 {
                    self.FavImage = Player.sharedInstance.playinfo(Url: AllSong[0].SongURL).artwork
                }
            } else {
                self.FavImage = UIImage(named: "favourite")!
            }
            
            
            self.PlayListTable.reloadData()
        })
    }
    
    

    
//    func InitPlayList() {
//          self.PlaylistName = CoreDataModel.sharedInstance.AllPlayListName(entity: CDPlaylist)
//          self.PlaylistName = self.PlaylistName.sorted(by: {$0.name! < $1.name! })
//      }
    
    
    
    
//    func LoadPlaysongInPlist( completion:@escaping (_ results:Bool, _ error:Error?) -> ()) {
//        self.SongCount = []
//        DispatchQueue.main.async {
//            for item in self.PlaylistName {
//                self.SongCount.append(CoreDataModel.sharedInstance.SongSCount(entity: CDAllPlayList, listName: item.name!).count)
//            }
//            completion(true, nil)
//        }
//    }
    
    
    func LoadPlaysongInPlist( completion:@escaping (_ results:Bool, _ error:Error?) -> ()) {
        self.SongCount = []
        self.PlaylistFirstSong.removeAll()
        
        DispatchQueue.main.async {
            for item in self.PlaylistName {
                let SongUrls = CoreDataModel.sharedInstance.SongSCount(entity: CDAllPlayList, listName: item.name!)
                
                if SongUrls.count > 0 {
                    if SongUrls[0].contains("/") {
                        self.PlaylistFirstSong.append(Player.sharedInstance.playinfo(Url: URL(fileURLWithPath: self.documentDirectoryPath+SongUrls[0])).artwork)
                    } else {
                        let itemUrl = self.getSongItem(persistantID: SongUrls[0])!.value(forProperty: MPMediaItemPropertyAssetURL) as! URL
                        self.PlaylistFirstSong.append(Player.sharedInstance.playinfo(Url: itemUrl).artwork)
                    }
                } else {
                    self.PlaylistFirstSong.append(UIImage(named: "playlist placeholder")!)
                }
                

                self.SongCount.append(SongUrls.count)
                CoreDataModel.sharedInstance.InsertPlayList(CDPlaylist, PlayList: item.name!, SongList: SongUrls.count)
                
            }
            completion(true, nil)
        }
    }
    
    
    func getSongItem(persistantID: String) -> MPMediaItem? {
            let songQuery = MPMediaQuery.songs()
            songQuery.addFilterPredicate(noCloudPre)
            songQuery.addFilterPredicate(MPMediaPropertyPredicate(value: persistantID,
                                        forProperty: MPMediaItemPropertyPersistentID,
                                        comparisonType: MPMediaPredicateComparison.equalTo))
            return songQuery.items?[0]
        }
    
    
    
    
    
    func AddSongs(PlaylistName:String) {
        if AllSongInfo.count > 0 {
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayListSongs") as! PlayListSongs
                vc.PlaylistName = PlaylistName
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
    @IBAction func Back(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
}




extension PlayListViewController: UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 70
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 4
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 || section == 1 || section == 2 {
            return 1
        } else {
            return self.FilteredPlayLists.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        switch (indexPath.section) {
        
            
        case 0:
            
            self.MusicCell = (self.PlayListTable.dequeueReusableCell(withIdentifier: "Favorite") as! MusicTableViewCell?)
            
            self.MusicCell!.SongsLbl.text = "Favourite Songs"
            self.MusicCell!.SongsSubLbl.text = "\(self.Favorite.count) Songs"
            self.MusicCell!.MenuBtn.tag = indexPath.row
            self.MusicCell!.Slid1.LabelBorder(color: UIColor.white, radius: 3)
            self.MusicCell!.Slid2.LabelBorder(color: UIColor.white, radius: 3)
            self.MusicCell!.MusicImage.ImageBorder(color: UIColor.white, radius: 3)
            self.MusicCell!.MusicImage.image = self.FavImage
            self.MusicCell!.MusicImage.backgroundColor = HexColorConvert().hexStringToUIColor(hex: "38373C")
            self.MusicCell!.MenuBtn.isHidden = true
            self.MusicCell!.MenuBtnImg.isHidden = true
            
        case 1:
            self.MusicCell = (self.PlayListTable.dequeueReusableCell(withIdentifier: "PlaylistTitle") as! MusicTableViewCell?)
            return self.MusicCell!
        case 2:
            self.MusicCell = (self.PlayListTable.dequeueReusableCell(withIdentifier: "CreatePlaylist") as! MusicTableViewCell?)
            
            return self.MusicCell!
        case 3:
            
            self.MusicCell = (self.PlayListTable.dequeueReusableCell(withIdentifier: "Playlist") as! MusicTableViewCell?)
//            self.MusicCell?.MusicImage.image = UIImage(named: "playlist")
            self.MusicCell!.SongsLbl.text = self.FilteredPlayLists[indexPath.row].name
//            self.MusicCell!.SongsSubLbl.text = "\(self.SongCount[indexPath.row]) Songs"
            self.MusicCell!.SongsSubLbl.text = "\(self.FilteredPlayLists[indexPath.row].songs) Songs"
            self.MusicCell!.Slid1.LabelBorder(color: UIColor.white, radius: 3)
            self.MusicCell!.Slid2.LabelBorder(color: UIColor.white, radius: 3)
            self.MusicCell!.MusicImage.ImageBorder(color: UIColor.white, radius: 3)
            self.MusicCell!.MenuBtn.isHidden = false
            self.MusicCell!.MenuBtnImg.isHidden = false
            
            self.MusicCell!.MusicImage.backgroundColor = HexColorConvert().hexStringToUIColor(hex: "38373C")
            if self.PlaylistFirstSong.count > indexPath.row {
                self.MusicCell!.MusicImage.image = self.PlaylistFirstSong[self.PlaylistName.map({$0.name}).firstIndex(of: self.MusicCell!.SongsLbl.text!) ?? indexPath.row]
            }
            
            self.MusicCell!.MenuBtn.tag = indexPath.row
            self.MusicCell!.MenuBtn.addTarget(self, action: #selector(Share_Action), for: .touchUpInside)
            
            return self.MusicCell!
                    
        default: break
        }
        
        return self.MusicCell!
      }

    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        tableView.deselectRow(at: indexPath, animated: true)
        
        switch indexPath.section {
        case 0:
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "FolderSongsViewController") as! FolderSongsViewController
                vc.SongsTitle = "Favourite Songs"
                vc.FolderUrl = ""
                vc.AddEnable = true
                vc.FavEnable = true
                vc.Favorite = CoreDataModel.sharedInstance.FavSongList(entity: CDFavorite)

            self.navigationController?.pushViewController(vc, animated: true)
            break
        case 2:
            Xib_Support().PlaylistXIBPreView(MainVu: self.view, SourceVc: self)
        default:
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "FolderSongsViewController") as! FolderSongsViewController
                vc.SongsTitle = self.FilteredPlayLists[indexPath.row].name!
                vc.FolderUrl = ""
                vc.AddEnable = false
            self.navigationController?.pushViewController(vc, animated: true)
        }

    }
    
     
    
    @objc func Share_Action(sender: UIButton!) {
        
        self.ReloadTable(Enable:false)
            
        if self.PlaylistName.count > sender.tag {
            if let SongName:String = self.PlaylistName[sender.tag].name {
                let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
                 
                alert.addAction(UIAlertAction(title: "Rename", style: .default , handler:{ (UIAlertAction)in
                    self.ReloadTable(Enable:true)
                    Xib_Support().PlaylistXIBPreView(MainVu: self.view, SourceVc: self, Rename: true, PlistName:self.PlaylistName[sender.tag].name!)
                }))
                
                alert.addAction(UIAlertAction(title: "Delete", style: .default , handler:{ (UIAlertAction) in
                    CoreDataModel.sharedInstance.deleteAllData(entity: CDAllPlayList, PlistName: self.PlaylistName[sender.tag].name!, completion: {DeleteStatus,_ in
                        
                        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.3) {
                            if DeleteStatus {
                                self.InitList()
                                self.view.makeToast("Playlist Deleted", duration: 2.0, position: .center)
                            } else {
                                self.view.makeToast("Try later", duration: 2.0, position: .center)
                            }
                            self.ReloadTable(Enable:true)
                            self.search_Call()
                        }
                     })
                   }))

                alert.addAction(UIAlertAction(title: "Cancel", style: .destructive , handler:{_ in 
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
        } else {
            self.ReloadTable(Enable:true)
        }
    }
    
    
    
    func ReloadTable(Enable:Bool) {
        DispatchQueue.main.async {
            self.DeleteSheld.isHidden = Enable
            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
                self.DeleteSheld.isHidden = true
            }
        }
    }
    
    
}




////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


extension PlayListViewController: UITextFieldDelegate {

      func textFieldShouldReturn(_ textField: UITextField) -> Bool {
          self.search_Call()
          return true;
      }
    
    
    func textFieldDidChangeSelection(_ textField: UITextField) {
        self.CloseIcon.isHidden = self.SearchTxt.text == ""
        self.CloseBtn.isHidden = self.SearchTxt.text == ""
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        self.CloseIcon.isHidden = true
        self.CloseBtn.isHidden = true
        self.search_Call()
    }
    
    
    
    @IBAction func clearSearch_Action(_ sender: Any) {
        self.SearchTxt.text = ""
        self.CloseIcon.isHidden = true
        self.CloseBtn.isHidden = true
        self.search_Call()
    }
    
    
    
//FilteredPlayLists:[PlaylistName] = []
//
//var PlaylistName:[PlaylistName] = []


    
    
    func search_Call() {
        
        if self.SearchTxt.text! == "" {
            self.FilteredPlayLists = PlaylistName
        } else {
            self.FilteredPlayLists = PlaylistName.filter {$0.name!.localizedCaseInsensitiveContains("\(self.SearchTxt.text!)")}
            if self.FilteredPlayLists.count <= 0 {
                DispatchQueue.main.async {
                    self.view.makeToast("No playlist found", duration: 2.0, position: .center)
                }
            }
        }
        
        
        DispatchQueue.main.async {
            self.PlayListTable.reloadData()
        }
        self.SearchTxt.resignFirstResponder()
        
    }
    
    
    

    
}
