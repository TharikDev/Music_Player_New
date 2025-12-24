//
//  PlayList.swift
//  Music Player
//
//  Created by ajayprasanth on 15/02/24.
//

import UIKit
import MediaPlayer

class PlayList: UIView, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var FolderTable: UITableView!
    @IBOutlet weak var PlayListHeight: NSLayoutConstraint!
    
    
    var FolderList: [String] = []
    var PlaylistName:[PlaylistName] = []
    var SongPath:String = ""
    var PlaylistFirstSong:[UIImage] = []
    
    var MainView:UIViewController!
    
    let documentDirectoryPath:String = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
    
    var SongCount:[Int] = []
    let noCloudPre = MPMediaPropertyPredicate(value: NSNumber(booleanLiteral: false),
                                                  forProperty: MPMediaItemPropertyIsCloudItem)
    
    
    
    override func draw(_ rect: CGRect) {
        FolderTable.delegate = self
        FolderTable.dataSource = self
        
        self.FolderTable.register(UINib(nibName: "HighliteTCell", bundle: nil), forCellReuseIdentifier: "HighliteTCell")
        
        self.PlaylistName = CoreDataModel.sharedInstance.AllPlayListName(entity: CDPlaylist)
        
        self.LoadPlaysongInPlist(completion: {_,_ in
            self.FolderTable.reloadData()
        })
        
        
        DispatchQueue.main.async {
            if self.PlaylistName.count < 3 {
                self.PlayListHeight.constant = CGFloat(130+(70*self.PlaylistName.count))
            } else {
                self.PlayListHeight.constant = 130+(70*3)
            }
        }
        
        
        
    }
    
    
    func LoadPlaysongInPlist( completion:@escaping (_ results:Bool, _ error:Error?) -> ()) {
        self.SongCount = []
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
    
    
    

    @IBAction func Close_Action(_ sender:UIButton) {
        self.removeFromSuperview()
    }
    
    
    @IBAction func AddToPlaylist_Action(_ sender:UIButton) {
        self.removeFromSuperview()
        DispatchQueue.main.async {
            self.Create_Playlist_Action()
        }
    }
    
    
    
    
    
    
    func Create_Playlist_Action() {
        
        let alert = UIAlertController(title: nil, message: "Add new playlist", preferredStyle: .alert)

        alert.addTextField { (textField) in
            textField.placeholder = "Playlist"
        }
 
        alert.addAction(UIAlertAction(title: "Cancel", style: .destructive, handler: { [weak alert] (_) in
             
        }))
        
        alert.addAction(UIAlertAction(title: "Save", style: .default, handler: { [weak alert] (_) in
            let textField = alert?.textFields![0]
            
            if self.PlaylistName.map({$0.name}).contains(textField?.text) {
                self.MainView.view.makeToast("Playlist Already Exist", duration: 2.0, position: .center)
            } else if textField?.text != "" {
                CoreDataModel.sharedInstance.InsertPlayList(CDPlaylist, PlayList: textField!.text!)
                DispatchQueue.main.async {
                    CoreDataModel.sharedInstance.InsertPlayListSongs(CDAllPlayList, listName: textField!.text!, songUrl: self.SongPath)
                    self.MainView.view.makeToast("Playlist created and song added", duration: 2.0, position: .center)
                }
            } else {
                self.MainView.view.makeToast("Enter name", duration: 2.0, position: .center)
            }
            
        }))
        
        MainView.present(alert, animated: true, completion: nil)
    }
    
    
    
     
}



extension PlayList {
    
    // MARK:- Tableview Delegate
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 70
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.PlaylistFirstSong.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        
        let cell = (self.FolderTable.dequeueReusableCell(withIdentifier: "HighliteTCell") as! HighliteTCell?)
        
//            cell!.CellVu.layer.borderColor = PrimaryColor.withAlphaComponent(0.5).cgColor
//            cell!.CellVu.backgroundColor = HexColorConvert.shared.hexStringToUIColor(hex: "E5E5E5")
//            cell!.CellVu.layer.borderWidth = 1.0
        
             cell!.Slid1.LabelBorder(color: UIColor.white, radius: 3)
             cell!.Slid2.LabelBorder(color: UIColor.white, radius: 3)
             cell!.MusicImage.ImageBorder(color: UIColor.white, radius: 3)
        
            cell!.MusicImage.image = self.PlaylistFirstSong[indexPath.row]
            cell!.backgroundColor = UIColor.clear
            cell!.FolderNAme.text = self.PlaylistName[indexPath.row].name
            cell!.FolderSongs.text = "\(self.SongCount[indexPath.row]) Songs"
        
                
        return cell!
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        DispatchQueue.main.async {
//            CoreDataModel.sharedInstance.InsertPlayListSongs(CDAllPlayList, listName: self.PlaylistName[indexPath.row].name!, songUrl: self.SongPath)
            CoreDataModel.sharedInstance.CheckInsertPlayListSongs(CDAllPlayList, listName: self.PlaylistName[indexPath.row].name!, songUrl: self.SongPath, completion: {results in 
                if results {
                    self.MainView.view.makeToast("Song already added", duration: 2.0, position: .center)
                } else {
                    self.MainView.view.makeToast("Song Added in '\(self.PlaylistName[indexPath.row].name!)' ", duration: 2.0, position: .center)
                }
            })
            
            self.removeFromSuperview()
            
        }
        
        
        
//        (UIApplication.shared.keyWindow?.rootViewController)!.view.makeToast("Ad not Available", duration: 2.0, position: .bottom)
    }
    
//
}
