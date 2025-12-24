//
//  GetAllmp3CutSongs.swift
//  Music Player
//
//  Created by ajayprasanth on 01/10/24.
//

import UIKit

class GetAllmp3CutSongs: NSObject {

    
    static func GetAll() {
        AllCutSongInfo.removeAll()
        if GetAllmp3CutSongs.DownFolderExistOrNot(FileName: "MP3Cutter") {
            for item in FileFolderManage.getSignatureListUrl(FolderNAme: "MP3Cutter") {
                AllCutSongInfo.append(Player.sharedInstance.playinfo(Url: item))
            }
        }
    }
    
    
    
   static func DownFolderExistOrNot(FileName:String) -> Bool {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let documentsDirectory = paths[0]
        let docURL = URL(string: documentsDirectory)!
        let dataPath = docURL.appendingPathComponent(FileName)
        
       return FileManager.default.fileExists(atPath: dataPath.path)
    }
    
}

