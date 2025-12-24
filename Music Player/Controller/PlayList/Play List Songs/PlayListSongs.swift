//
//  PlayListSongs.swift
//  Music Player
//
//  Created by ajayprasanth on 01/02/24.
//

import UIKit
import CoreData
class PlayListSongs: UIViewController {

    @IBOutlet var MusicTable: UITableView!
    @IBOutlet var FolderTitle: UILabel!
    @IBOutlet var AddBtn: UIButton!
    @IBOutlet var SongSegment: UISegmentedControl!
    @IBOutlet var SortImg: UIImageView!
    @IBOutlet var SongSelectionVu: UIView!
    @IBOutlet weak var AudioConstrain: NSLayoutConstraint!
    @IBOutlet weak var Songcount: UILabel!
    
//    var PlayLists:[AllPlayList] = []
    
    var PlaylistName:String = ""
    var AscendingEnable:Bool = true
    
   
//    var SelectedSong:[Int] = []
    var SelectSong:[SongInfo] = []
    

    
    var MusicCell: MusicTableViewCell?
    override func viewDidLoad() {
        super.viewDidLoad()

        self.AddBtn.isEnabled = false
        self.SongSegment.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .selected)
        self.SongSegment.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .normal)
        AllSongInfo = AllSongInfo.sorted(by: {$0.AudioTitle < $1.AudioTitle })
        
        self.SongSelectionFrame()
        
        self.AddBtn.setTitleColor(UIColor.darkGray, for: .normal)
        self.SongSegment.selectedSegmentTintColor = PrimaryColor
    }
   
    
    
    func SongSelectionFrame() {
        UIView.animate(withDuration: 0.30, animations: {
            self.SongSelectionVu.transform = CGAffineTransform(translationX: 0 , y: self.SelectSong.count <= 0 ? 165:0)
        })
        UIView.animate(withDuration: 0.30, animations: {
            self.AudioConstrain.constant = self.SelectSong.count <= 0 ? 0:self.SongSelectionVu.frame.height
            self.view.layoutIfNeeded()
        })
        self.Songcount.text = "\(self.SelectSong.count)"
        
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.9)
//        Xib_Support().BGImageView_PopupXIBVu(MainVu: self.view)
    }
    
    override func viewDidAppear(_ animated: Bool) {
            UIView.animate(withDuration: 0.2, animations: {
                self.view.backgroundColor = UIColor.clear
            })
                    
        }
     
    
    
    
    
    
    @IBAction func Back(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func Sort(_ sender: Any) {
        self.SortImg.image = AscendingEnable ? UIImage(named: "order_D"):UIImage(named: "order_I")
        AscendingEnable.toggle()
        self.SwapAction(Index: self.SongSegment.selectedSegmentIndex)
    }
    
    
    
    
    @IBAction func Add_Action(_ sender: Any) {
        self.AddPlaysongInPlist(completion: {_,_ in
            DispatchQueue.main.async {
                (UIApplication.shared.keyWindow?.rootViewController)!.view.makeToast("Song added in playlist", duration: 2.0, position: .center)
            }
            self.navigationController?.popViewController(animated: true)
        })
    }
    
    
    @IBAction func SortList(_ sender: UISegmentedControl) {
        self.SwapAction(Index: sender.selectedSegmentIndex)
    }
    
    
    
    func SwapAction(Index:Int) {
        switch Index {
        case 0:
            AllSongInfo = AscendingEnable ? AllSongInfo.sorted(by: {$0.AudioTitle < $1.AudioTitle }):AllSongInfo.sorted(by: {$0.AudioTitle > $1.AudioTitle })
        case 1:
            AllSongInfo =  AscendingEnable ? AllSongInfo.sorted(by: {$0.AlbumName < $1.AlbumName }) : AllSongInfo.sorted(by: {$0.AlbumName > $1.AlbumName })
        case 2:
            AllSongInfo = AscendingEnable ? AllSongInfo.sorted(by: {$0.Artist < $1.Artist }) : AllSongInfo.sorted(by: {$0.Artist > $1.Artist })
        case 3:
            AllSongInfo = AscendingEnable ? AllSongInfo.sorted(by: {$0.Author < $1.Author }) : AllSongInfo.sorted(by: {$0.Author > $1.Author })
        default:
            break
        }
        
        DispatchQueue.main.async {
            self.MusicTable.reloadData()
        }
    }
    
    
    
    
    func AddPlaysongInPlist( completion:@escaping (_ results:Bool, _ error:Error?) -> ()) {

        DispatchQueue.main.async {
            var Path: String = ""
            
            for item in self.SelectSong {
                Path = ""
                if item.SongURL.path.contains("/Documents") {
                    Path = item.SongURL.path.components(separatedBy: "/Documents")[1]
                } else {
                    Path = item.SongURL.valueOf("id")!
                }
                CoreDataModel.sharedInstance.InsertPlayListSongs(CDAllPlayList, listName: self.PlaylistName, songUrl: Path)
            }
            completion(true, nil)
        }
    }
    
}


extension PlayListSongs: UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
      func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
          return AllSongInfo.count
      }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        self.MusicCell = (self.MusicTable.dequeueReusableCell(withIdentifier: "Music") as! MusicTableViewCell?)
        self.MusicCell!.SongsLbl.text =  self.FilteredTxt(SongInfo: AllSongInfo[indexPath.row])
        self.MusicCell!.SongsSubLbl.text = "\(AllSongInfo[indexPath.row].Duration)  \(AllSongInfo[indexPath.row].Contributor)"
        
        self.MusicCell!.MusicImage.image = AllSongInfo[indexPath.row].artwork

        if self.SelectSong.map({$0.AudioTitle}).contains(AllSongInfo[indexPath.row].AudioTitle) {
            self.MusicCell!.SelectedImg.image = UIImage(named: "tick")
            ImageTint.sharedInstance.imageTintcolorMethod(img: self.MusicCell!.SelectedImg!, colorVu: PrimaryColor)
        } else {
            self.MusicCell!.SelectedImg.image = UIImage(named: "untick")
        }
          return self.MusicCell!
      }
    
    
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        

        
        if self.SelectSong.map({$0.AudioTitle}).contains(AllSongInfo[indexPath.row].AudioTitle) {
            SelectSong = SelectSong.filter(){$0.AudioTitle != AllSongInfo[indexPath.row].AudioTitle}
        } else {
            SelectSong.append(AllSongInfo[indexPath.row])
        }
        
        self.MusicTable.reloadData()
        
        if SelectSong.count <= 0 {
            self.AddBtn.isEnabled = false
            self.AddBtn.setTitleColor(UIColor.darkGray, for: .normal)
        } else {
            self.AddBtn.isEnabled = true
            self.AddBtn.setTitleColor(UIColor.white, for: .normal)
        }
        
        self.SongSelectionFrame()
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


extension URL {
    func valueOf(_ queryParameterName: String) -> String? {
        guard let url = URLComponents(string: self.absoluteString) else { return nil }
        return url.queryItems?.first(where: { $0.name == queryParameterName })?.value
    }
}

extension Array where Element: Comparable {
    func containsSameElements(as other: [Element]) -> Bool {
        return self.count == other.count && self.sorted() == other.sorted()
    }
}

