//
//  PlayerLIstSupport.swift
//  Music Player
//
//  Created by ajayprasanth on 29/02/24.
//

import UIKit
import AVFoundation

class PlayerLIstSupport: NSObject {

    static let shared = PlayerLIstSupport()
     
    func DeleteFav(FileName: SongInfo, AllFavSongs: [String], completion:@escaping (_ Result:Bool)-> ()) {
        var Path:String = ""
        
        let jhsf = AllSongInfo.firstIndex{$0.AudioTitle == FileName.AudioTitle}!
        
        
        if AllSongInfo[jhsf].SongURL.path.contains("/Documents") {
            Path = AllSongInfo[jhsf].SongURL.path.components(separatedBy: "/Documents")[1]
        } else {
            Path = AllSongInfo[jhsf].SongURL.valueOf("id")!
        }
        
        
        if self.CheckStatus(AllFavSongs:AllFavSongs, CurrentUrl: AllSongInfo[jhsf].SongURL) {
            DispatchQueue.main.async {
                (UIApplication.shared.keyWindow?.rootViewController)!.view.makeToast("Favourite removed successfully", duration: 2.0, position: .center)
            }
            CoreDataModel.sharedInstance.deleteFavItem(entity: CDFavorite, songUrl: Path)
        } else {
            DispatchQueue.main.async {
                (UIApplication.shared.keyWindow?.rootViewController)!.view.makeToast("Favourite added successfully", duration: 2.0, position: .center)
            }
            CoreDataModel.sharedInstance.InsertFavSongs(CDFavorite, songUrl: Path)
        }
        
        
        completion(true)
    }
    
     

    
    
    func DeleteMultiSongs(AllFavSongs: [SongInfo], completion:@escaping (_ Result:Bool)-> ()) {
        
        for item in AllFavSongs {
            if FileManager.default.fileExists(atPath: item.SongURL.path) {
                try! FileManager.default.removeItem(atPath: item.SongURL.path)
                DispatchQueue.main.async {
                    
                    if let player: AVPlayer = Player.sharedInstance.player {
                        let Url:URL = self.urlOfCurrentlyPlayingInPlayer(player: player)!
                        if Url == item.SongURL {
                            App_Protocol.delegatePlayer?.minimisePlayerAndReset()
                            AllSongInfo = AllSongInfo.filter(){$0.SongURL != item.SongURL}
                            CurrentPlaylist = CurrentPlaylist.filter(){$0.SongURL != item.SongURL}
                        }
                    }
                    CoreDataModel.sharedInstance.deleteURLItem(entity: CDAllPlayList, URLitem: item.SongURL.path.components(separatedBy: "/Documents")[1])
                    CurrentPlaylist = CurrentPlaylist.filter(){$0.AudioTitle != item.AudioTitle}
                    AllSongInfo = AllSongInfo.filter(){$0.AudioTitle != item.AudioTitle}
                }
            }
        }
        
        completion(true)
    }
    
    
    
    func SaveMultiFav(AllFavSongs: [SongInfo],addRemoves:Bool, completion:@escaping (_ Result:Bool)-> ()) {
        
        DispatchQueue.main.async {
            var Path:String = ""
            
            for item in AllFavSongs {
                
                if item.SongURL.path.contains("/Documents") {
                    Path = item.SongURL.path.components(separatedBy: "/Documents")[1]
                } else {
                    Path = item.SongURL.valueOf("id")!
                }
                
                if addRemoves {
                    CoreDataModel.sharedInstance.deleteFavItem(entity: CDFavorite, songUrl: Path)
                } else {
                    CoreDataModel.sharedInstance.InsertFavSongs(CDFavorite, songUrl: Path)
                }
            }
        }
        
        completion(true)
    }
    
    
    func urlOfCurrentlyPlayingInPlayer(player : AVPlayer) -> URL? {
        return ((player.currentItem?.asset) as? AVURLAsset)?.url
    }
    
    
    
    func sharedImage(sharedUrl:URL, viewcontroller:UIViewController) {
        let shareTxt = "Play more songs @ \(APP_LINK)"
        let activityViewController = UIActivityViewController(activityItems: [sharedUrl, shareTxt], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = viewcontroller.view // so that iPads won't crash
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop, UIActivity.ActivityType.postToFacebook ]
        
        activityViewController.popoverPresentationController?.sourceRect = viewcontroller.view.bounds
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: viewcontroller.view.bounds.midX, y: viewcontroller.view.bounds.maxY, width: 0, height: 0)
        
        viewcontroller.present(activityViewController, animated: true, completion: nil)
        activityViewController.completionWithItemsHandler = { activity, success, items, error in
            FileManager.default.clearTmpDirectory()
        }
    }

    
    
    
    func sharedSelectedSongs(sharedUrl:[URL], viewcontroller:UIViewController) {
        
        let activityViewController = UIActivityViewController(activityItems: sharedUrl, applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = viewcontroller.view // so that iPads won't crash
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop, UIActivity.ActivityType.postToFacebook ]
        
        activityViewController.popoverPresentationController?.sourceRect = viewcontroller.view.bounds
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: viewcontroller.view.bounds.midX, y: viewcontroller.view.bounds.maxY, width: 0, height: 0)
        
        viewcontroller.present(activityViewController, animated: true, completion: nil)
        activityViewController.completionWithItemsHandler = { activity, success, items, error in
            FileManager.default.clearTmpDirectory()
        }
    }
    
    
    
    
    
    
    
    func CheckStatus(AllFavSongs: [String], CurrentUrl:URL) -> Bool {
        if AllFavSongs.contains("\(CurrentUrl.path.components(separatedBy: "/Documents").count == 2 ?  CurrentUrl.path.components(separatedBy: "/Documents")[1]:CurrentUrl.description.components(separatedBy: "id=")[1])") {
            return true
        } else {
            return false
        }
    }
    
    
    
    
    func CheckValue(_ Favorite:[String],_ FileName:SongInfo, _ Section:Int) -> String {
        let jhsf = AllSongInfo.firstIndex{$0.AudioTitle == FileName.AudioTitle}!
        if Favorite.contains("\(AllSongInfo[jhsf].SongURL.path.components(separatedBy: "/Documents").count == 2 ?  AllSongInfo[jhsf].SongURL.path.components(separatedBy: "/Documents")[1]:AllSongInfo[jhsf].SongURL.description.components(separatedBy: "id=")[1])") || Section == 4 {
            return "Remove from Favourites"
        } else {
            return "Add to Favourites"
        }
    }
    

    
    
    
    
    func FolderCheckValue(_ Favorite:[String],_ FileName:String) -> String {
        let jhsf = AllSongInfo.firstIndex{$0.AudioTitle == FileName}!
        if Favorite.contains("\(AllSongInfo[jhsf].SongURL.path.components(separatedBy: "/Documents").count == 2 ?  AllSongInfo[jhsf].SongURL.path.components(separatedBy: "/Documents")[1]:AllSongInfo[jhsf].SongURL.description.components(separatedBy: "id=")[1])") {
            return "Remove from Favourites"
        } else {
            return "Add to Favourites"
        }
    }

    
    
    
    
    
    
    
    
}
