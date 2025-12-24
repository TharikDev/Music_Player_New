//
//  GallaryDelete.swift
//  Music Player
//
//  Created by ajayprasanth on 27/11/24.
//

import UIKit
import Photos
import MediaPlayer


class GallaryDelete: NSObject {

    static var shared = GallaryDelete()
    
    func deleteMediaFromGallery(identifier: String) {
        let assets = PHAsset.fetchAssets(withLocalIdentifiers: [identifier], options: nil)
        
        PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.deleteAssets(assets)
        }) { success, error in
            if success {
                print("Media deleted successfully.")
            } else if let error = error {
                print("Error deleting media: \(error.localizedDescription)")
            }
        }
    } 

    
//    func removeItemFromPlaylist(item: MPMediaItem, playlist: MPMediaPlaylist) {
//        let mediaItems = [item]
//        
//        playlist.remove(mediaItems) { error in
//            if let error = error {
//                print("Error removing item: \(error.localizedDescription)")
//            } else {
//                print("Item removed from playlist successfully.")
//            }
//        }
//    }
    
    
}


