//
//  SongselectVC.swift
//  Music Player
//
//  Created by ajayprasanth on 06/03/24.
//

import UIKit
import AVFAudio
import MediaPlayer

class SongselectVC: UIViewController, UIDocumentPickerDelegate {
    
    
    @IBOutlet var MusicTable: UITableView!
    @IBOutlet weak var AudioConstrain: NSLayoutConstraint!
    @IBOutlet var SongSelectionVu: UIView!
    @IBOutlet var HeartImage: UIImageView!
    @IBOutlet weak var SearchTxt: UITextField!
    
    @IBOutlet var CloseIcon: UIImageView!
    @IBOutlet var CloseBtn: UIButton!
    @IBOutlet var NoSongsLbl: UILabel!
    @IBOutlet var Add_Music: UIButton!
    
    
    var MusicCell: MusicTableViewCell?
    var SelectSong:[SongInfo] = []
    var Favorite: [String] = []
    var SelectedFavorite: [String] = []
    var ListedSongInfo: [SongInfo] = []
    var LoaderVu = Music_Player.Loader()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.initList(clear: true)
        self.SongSelectionVu.transform = CGAffineTransform(translationX: 0 , y: 165)
        self.AudioConstrain.constant = 0
        self.SearchTxt.delegate = self
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.HeartImage!, colorVu: PrimaryColor)
        Add_Music.layer.cornerRadius = 6
        Add_Music.layer.masksToBounds = true
    }
    
    

    func initList(clear:Bool) {
        self.ListedSongInfo = AllSongInfo.sorted(by: {$0.AudioTitle < $1.AudioTitle })
        if clear {
            self.SelectSong = []
        }
        self.NoSongsLbl.isHidden = (self.ListedSongInfo.count > 0)
        
        // ===== BUG 12 FIX: Import Music "+" icon disappearing =====
        // OLD BUGGY CODE - Button hidden after importing songs:
        // self.Add_Music.isHidden = (self.ListedSongInfo.count > 0)
        //
        // NEW FIXED CODE - Always keep "+" button visible:
        self.Add_Music.isHidden = false
        
        self.MusicTable.reloadData()
        self.Favorite = CoreDataModel.sharedInstance.FavSongList(entity: CDFavorite)
        Add_Music.backgroundColor = PrimaryColor
    }
            
    
    
    
    @IBAction func Fav_Action(_ sender: Any) {
        
        let newArray  = self.Favorite.filter { (string) -> Bool in
            return SelectedFavorite.contains(string)
        }
        
        if SelectedFavorite.count == newArray.count && SelectedFavorite.count != 0 {
            PlayerLIstSupport.shared.SaveMultiFav(AllFavSongs: self.SelectSong, addRemoves: true, completion: {_ in
                DispatchQueue.main.async {
                    self.view.makeToast("Favourite removed successfully", duration: 2.0, position: .center)
                }
                self.HeartImage.image = UIImage(named: "heart")
                self.initList(clear: false)
            })
        } else {
            PlayerLIstSupport.shared.SaveMultiFav(AllFavSongs: self.SelectSong, addRemoves: false, completion: {_ in
                DispatchQueue.main.async {
                    self.view.makeToast("Favourite added successfully", duration: 2.0, position: .center)
                }
                self.HeartImage.image = UIImage(named: "Red heart")
                self.initList(clear: false)
            })
        }
        
        
        ImageTint.sharedInstance.imageTintcolorMethod(img: self.HeartImage!, colorVu: PrimaryColor)
    
    }
    
    
    // ==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>
    // ==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>
    
    @IBAction func AddMusic_Action(_ sender: Any) {
        
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)

            alert.addAction(UIAlertAction(title: "Sync From Mac", style: .default , handler:{ (UIAlertAction)in
                
                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SyncViewController") as! SyncViewController
                self.present(vc, animated: true, completion: nil)
                
            }))

            if !checkPermissionForMusic() {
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
    
    private func checkPermissionForMusic() -> Bool {
        switch MPMediaLibrary.authorizationStatus() {
        case .authorized:
            return true
        default:
            return false
        }
    }
    
    
    // ==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>
    // ==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>
    
    @IBAction func Share_Action(_ sender: Any) {
        var Songurl:[URL] = []
         
        self.LoaderVu.Load(sourceL: self, lodertxt: "File loading")
        getURl(i: 0)
        
        func getURl(i:Int) {
            if let SongID:UInt64 = UInt64(SelectSong[i].SongURL.PathSelection()) {
                SongToData.fetchMediaData(by: UInt64(SelectSong[i].SongURL.PathSelection())!, filename: SelectSong[i].AudioTitle, completion: { DataAudio in
                    Songurl.append(DataAudio!)
                    if Songurl.count < self.SelectSong.count {
                        getURl(i:Songurl.count)
                    } else {
                        DispatchQueue.main.async {
                            self.LoaderVu.close()
                            PlayerLIstSupport.shared.sharedSelectedSongs(sharedUrl: Songurl, viewcontroller: self)
                        }
                    }
                    
                })
            } else {
                Songurl.append(SelectSong[i].SongURL)
                if Songurl.count < self.SelectSong.count {
                    getURl(i:Songurl.count)
                } else {
                    DispatchQueue.main.async {
                        self.LoaderVu.close()
                        PlayerLIstSupport.shared.sharedSelectedSongs(sharedUrl: Songurl, viewcontroller: self)
                    }
                }
            }
            
        }
        
//        PlayerLIstSupport.shared.sharedSelectedSongs(sharedUrl: SelectSong.map({$0.SongURL}), viewcontroller: self)
    }
    
    
    
    @IBAction func Delete_Action(_ sender: Any) {
        
        if self.SelectSong.count > 0 {
            let alert = UIAlertController(title: "Are you sure ?", message: "Selected songs will be deleted permanently", preferredStyle: UIAlertController.Style.alert)

            alert.addAction(UIAlertAction(title: "Cancel", style: UIAlertAction.Style.default, handler: {_ in
                
            }))
            
            alert.addAction(UIAlertAction(title: "Delete", style: UIAlertAction.Style.destructive, handler: {_ in
                PlayerLIstSupport.shared.DeleteMultiSongs(AllFavSongs: self.SelectSong, completion: {_ in
                    DispatchQueue.main.async {
                        self.view.makeToast("Song(s) Deleted", duration: 2.0, position: .center)
                        self.initList(clear: true)
                        self.SongSelectionFrame()
                    }
                })
            }))

            // show the alert
            self.present(alert, animated: true, completion: nil)
        } else {
            DispatchQueue.main.async {
                self.view.makeToast("Select the songs to delete", duration: 2.0, position: .center)
            }
        }

    }
    
    
    @IBAction func Back(_ sender: Any) {
        if ((Player.sharedInstance.player?.isPlaying) != nil) {
            App_Protocol.delegatePlayer?.MaximisePlayer()
        }
        navigationController?.popViewController(animated: true)
    }
     
    
    
    
    
  
    
}




extension SongselectVC: UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
      func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
          return self.ListedSongInfo.count
      }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        self.MusicCell = (self.MusicTable.dequeueReusableCell(withIdentifier: "Music") as! MusicTableViewCell?)
        self.MusicCell!.SongsLbl.text =  self.ListedSongInfo[indexPath.row].AudioTitle
        self.MusicCell!.SongsSubLbl.text = "\(self.ListedSongInfo[indexPath.row].Contributor)"
        
        self.MusicCell!.MusicImage.image = ListedSongInfo[indexPath.row].artwork
        

//        self.MusicCell!.SongTime.text = self.ListedSongInfo[indexPath.row].Duration
//        self.MusicCell!.SongImage.image = self.ListedSongInfo[indexPath.row].artwork
        
            self.MusicCell!.SelectedImg.isHidden = true
        if self.SelectSong.map({$0.AudioTitle}).contains(self.ListedSongInfo[indexPath.row].AudioTitle) {
            self.MusicCell!.SelectedImg.image = UIImage(named: "tick")
            ImageTint.sharedInstance.imageTintcolorMethod(img: self.MusicCell!.SelectedImg!, colorVu: PrimaryColor)
        } else {
            self.MusicCell!.SelectedImg.image = UIImage(named: "untick")
        }
          return self.MusicCell!
      }
    
    
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        App_Protocol.delegatePlayer?.resetPlayer()
        App_Protocol.delegatePlayer?.RemoveBottomPlayer()
        DispatchQueue.main.async {
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "Mp3CutterVc") as! Mp3CutterVc
                vc.musicURL = self.ListedSongInfo[indexPath.row].SongURL
                vc.fileName = self.ListedSongInfo[indexPath.row].AudioTitle
                vc.SelectedSongInfo = self.ListedSongInfo[indexPath.row] 
            
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
        
//        if self.SelectSong.map({$0.AudioTitle}).contains(self.ListedSongInfo[indexPath.row].AudioTitle) {
//            SelectSong = SelectSong.filter(){$0.AudioTitle != self.ListedSongInfo[indexPath.row].AudioTitle}
//        } else {
//            SelectSong.append(self.ListedSongInfo[indexPath.row])
//        }
// 
//        SelectedFavorite = SelectSong.map({$0.SongURL.PathSelection()})
//        
//        let newArray  = self.Favorite.filter { (string) -> Bool in
//            return SelectedFavorite.contains(string)
//        }
//        
//        if SelectedFavorite.count == newArray.count && SelectedFavorite.count != 0 {
//            self.HeartImage.image = UIImage(named: "Red heart")
//        } else {
//            self.HeartImage.image = UIImage(named: "heart")
//        }
//        
//        ImageTint.sharedInstance.imageTintcolorMethod(img: self.HeartImage!, colorVu: PrimaryColor)
        
//        self.MusicTable.reloadData()
//        self.SongSelectionFrame()
    }
       
    
    
    func SongSelectionFrame() {
        UIView.animate(withDuration: 0.30, animations: {
            self.SongSelectionVu.transform = CGAffineTransform(translationX: 0 , y: self.SelectSong.count <= 0 ? 165:0)
        })
        UIView.animate(withDuration: 0.30, animations: {
            self.AudioConstrain.constant = self.SelectSong.count <= 0 ? 0:-40
            self.view.layoutIfNeeded()
        })
    }
    
    
 
}



extension SongselectVC: UITextFieldDelegate {

      func textFieldShouldReturn(_ textField: UITextField) -> Bool {
          self.search_Call()
          return true;
      }
    
    
    func textFieldDidChangeSelection(_ textField: UITextField) {
        self.CloseIcon.isHidden = self.SearchTxt.text == ""
        self.CloseBtn.isHidden = self.SearchTxt.text == ""
    }
    
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField.text! == "" {
            self.CloseIcon.isHidden = true
            self.CloseBtn.isHidden = true
            self.search_Call()
        }
     }
    
    
    
    @IBAction func clearSearch_Action(_ sender: Any) {
        self.SearchTxt.text = ""
        self.CloseIcon.isHidden = true
        self.CloseBtn.isHidden = true
        self.search_Call()
    }
    
    
    
    
    
    
    func search_Call() {
        
        if self.SearchTxt.text! == "" {
            self.ListedSongInfo = AllSongInfo.sorted(by: {$0.AudioTitle < $1.AudioTitle })
        } else {
            self.ListedSongInfo = AllSongInfo.filter {$0.AudioTitle.localizedCaseInsensitiveContains("\(self.SearchTxt.text!)")}
        }
        
        DispatchQueue.main.async {
            self.NoSongsLbl.isHidden = (self.ListedSongInfo.count > 0)
            self.Add_Music.isHidden = (self.ListedSongInfo.count > 0)
            self.MusicTable.reloadData()
        }
        self.SearchTxt.resignFirstResponder()
        
    }
    
    

    
}









extension URL {
    func PathSelection() -> String {
        var Path:String = ""
        if self.path.contains("/Documents") {
            Path = self.path.components(separatedBy: "/Documents")[1]
        } else {
            Path = self.valueOf("id")!
        }
        return Path
    }
}




extension SongselectVC {
    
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
                        print("Error :",error!.localizedDescription as String)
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
            
        DispatchQueue.main.async {
            // ===== BUG 2 FIX: Re-importing same song shows wrong message =====
            // OLD BUGGY CODE - Always showed "Imported successfully" even for duplicates:
            // if AllSongInfo.map({$0.SongURL}).contains(fileURL) {
            //     self.view.makeToast("Song Already imported", duration: 2.0, position: .center)
            // } else {
            //     self.ListedSongInfo.removeAll()
            //     AllSongInfo.append(Player.sharedInstance.playinfo(Url: fileURL))
            //     self.ListedSongInfo = AllSongInfo
            //     self.initList(clear: true)
            // }
            // if intex >= urlCount.count-1 {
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
                self.ListedSongInfo.removeAll()
                AllSongInfo.append(Player.sharedInstance.playinfo(Url: fileURL))
                self.ListedSongInfo = AllSongInfo
                self.initList(clear: true)
            }
            
            if intex >= urlCount.count-1 {
                // Only show success message if at least one song was imported (not all duplicates)
                if !isDuplicate {
                    self.view.makeToast("Imported successfully", duration: 2.0, position: .center)
                }
            } else {
                self.CollectAllSongs(URLs: urlCount, intex: intex+1)
            }
        }
    }


}
