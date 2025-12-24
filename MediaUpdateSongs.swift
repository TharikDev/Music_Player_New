//
//  MediaUpdateSongs.swift
//  Music Player
//
//  Created by ajayprasanth on 29/11/24.
//

import UIKit
import MediaPlayer

class MediaUpdateSongs: NSObject {
    
    static var Shared = MediaUpdateSongs()

    func fetchAllMusic( completion:@escaping (_ results:Bool, _ error:Error?) -> ()) {
        
        FileFolderManage.sharedInstance.videoFile()
                
        let status = MPMediaLibrary.authorizationStatus()
                switch status {
                case .authorized:
                    fetchAllAudio(completion: {_,_ in
                        GetAllSongsfromDirectory()
                    })
                    break
                case .notDetermined:
                    MPMediaLibrary.requestAuthorization() { status in
                        if status == .authorized {
                            self.fetchAllAudio(completion: {_,_ in
                                GetAllSongsfromDirectory()
                            })
                        } else {
                            UserDefaults.standard.setValue(true, forKey: "PermissionDenied")
                            GetAllSongsfromDirectory()
                        }
                    }
                    break
                default:
                    GetAllSongsfromDirectory()
                    break
                }
        
        
        func GetAllSongsfromDirectory() {
            DispatchQueue.main.async {
                for item in ALLFILES {
                    AllSongInfo.append(Player.sharedInstance.playinfo(Url: item))
                }
                completion(true, nil)
            }
        }
    }
    
    
    func fetchAllAudio( completion:@escaping (_ results:Bool, _ error:Error?) -> ()) {
        
            let predicate: MPMediaPropertyPredicate = MPMediaPropertyPredicate(value: MPMediaType.music.rawValue, forProperty: MPMediaItemPropertyMediaType)

            let query: MPMediaQuery = MPMediaQuery.init()
            query.addFilterPredicate(predicate)
        
            if let items:[MPMediaItem] = query.items {
                for item : MPMediaItem in items {
                    if let ItemUrl:URL = item.assetURL {
                        AllSongInfo.append(Player.sharedInstance.playinfo(Url: ItemUrl))
                    }
                }
            }
        
            completion(true, nil)
     }
    
    
    
//    self.fetchAllMusic(completion: {_,_ in
//        GetAllmp3CutSongs.GetAll()
//    })
    
}

