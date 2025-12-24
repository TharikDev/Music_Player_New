//
//  SaveMP3Operation.swift
//  Music Player
//
//  Created by ajayprasanth on 07/10/24.
//

import UIKit
import Foundation
import MediaPlayer


class SaveMP3Operation: Operation {
    let directoryURL: URL
    
    init(directoryURL: URL) {
        self.directoryURL = directoryURL
    }
    
    override func main() {
        // Check if the operation is canceled
        if self.isCancelled {
            return
        }
    }
}





class SongToData: Operation {
    
    static func fetchMediaData(by id: UInt64, filename:String,  completion: @escaping (URL?) -> Void) {
        
        print("id :",id)
        
        let query = MPMediaQuery.songs()
        let predicate = MPMediaPropertyPredicate(value: NSNumber(value: id),
                                                 forProperty: MPMediaItemPropertyPersistentID)
        query.addFilterPredicate(predicate)
        
        if let items = query.items, let mediaItem = items.first {
            if let assetURL = mediaItem.assetURL {
                // Create an AVAsset from the URL
                let asset = AVURLAsset(url: assetURL)
                
                // Export the audio file data using AVAssetExportSession   AVAssetExportPresetAppleM4A
                let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A)
                let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(filename).m4a")
                
                exporter?.outputURL = tempURL
                exporter?.outputFileType = .m4a
                exporter?.exportAsynchronously {
                    if exporter?.status == .completed {
                        completion(exporter?.outputURL)
                    } else {
                        print("Export failed: \(String(describing: exporter?.error))")
                        completion(nil)
                    }
                }
            } else {
                print("Media item does not have a valid asset URL")
                completion(nil)
            }
        } else {
            print("No media items found")
            completion(nil)
        }
    }


}
