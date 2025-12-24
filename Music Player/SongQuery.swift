//
//  SongQuery.swift
//  Music Player
//
//  Created by ajayprasanth on 04/11/23.
//
//
//import Foundation
//import MediaPlayer
//
//struct SongInfo {
//
//    var albumTitle: String
//    var artistName: String
//    var songTitle:  String
//
//    var songId   :  NSNumber
//}

//struct AlbumInfo {
//
//    var albumTitle: String
//    var songs: [SongInfo]
//}
//
//class SongQuery {
//
//    func get(songCategory: String) -> [AlbumInfo] {
//
//        var albums: [AlbumInfo] = []
//         let albumsQuery: MPMediaQuery
//        if songCategory == "Artist" {
//            albumsQuery = MPMediaQuery.artists()
//
//        } else if songCategory == "Album" {
//            albumsQuery = MPMediaQuery.albums()
//
//        } else {
//            albumsQuery = MPMediaQuery.albums()
//        }
//
//
//       // let albumsQuery: MPMediaQuery = MPMediaQuery.albums()
//        let albumItems: [MPMediaItemCollection] = albumsQuery.collections! as [MPMediaItemCollection]
//      //  var album: MPMediaItemCollection
//
//        for album in albumItems {
//
//            let albumItems: [MPMediaItem] = album.items as [MPMediaItem]
//           // var song: MPMediaItem
//
//            var songs: [SongInfo] = []
//
//            var albumTitle: String = ""
//
//            for song in albumItems {
//                if songCategory == "Artist" {
//                    albumTitle = song.value( forProperty: MPMediaItemPropertyArtist ) as! String
//
//                } else if songCategory == "Album" {
//                    albumTitle = song.value( forProperty: MPMediaItemPropertyAlbumTitle ) as! String
//
//
//                } else {
//                    albumTitle = song.value( forProperty: MPMediaItemPropertyAlbumTitle ) as! String
//                }
//
//                let songInfo: SongInfo = SongInfo(
//                    albumTitle: song.value( forProperty: MPMediaItemPropertyAlbumTitle ) as! String,
//                    artistName: song.value( forProperty: MPMediaItemPropertyArtist ) as! String,
//                    songTitle:  song.value( forProperty: MPMediaItemPropertyTitle ) as! String,
//                    songId:     song.value( forProperty: MPMediaItemPropertyPersistentID ) as! NSNumber
//                )
//                songs.append( songInfo )
//            }
//
//            let albumInfo: AlbumInfo = AlbumInfo(
//
//                albumTitle: albumTitle,
//                songs: songs
//            )
//
//            albums.append( albumInfo )
//        }
//
//        return albums
//
//    }
//
//    func getItem( songId: NSNumber ) -> MPMediaItem {
//
//        let property: MPMediaPropertyPredicate = MPMediaPropertyPredicate( value: songId, forProperty: MPMediaItemPropertyPersistentID )
//
//        let query: MPMediaQuery = MPMediaQuery()
//        query.addFilterPredicate( property )
//
//        var items: [MPMediaItem] = query.items! as [MPMediaItem]
//
//        return items[items.count - 1]
//
//    }
//
//
//
//
//
//        var albums: [AlbumInfo] = []
//        var songQuery: SongQuery = SongQuery()
//        var audio: AVAudioPlayer?
//
//    func viewDidLoadww() {
//            MPMediaLibrary.requestAuthorization { (status) in
//                if status == .authorized {
//                    self.albums = self.songQuery.get(songCategory: "")
//                }
//            }
//        }
//
//
//
//}
//
//
//
//


import MediaPlayer



struct Song {

    var albumTitle: String
    var artistName: String
    var songTitle:  String
    var songId   :  NSNumber
}





class SongQuery {
    
    var url:NSURL!
    let audioInfo = MPNowPlayingInfoCenter.default()
    var nowPlayingInfo:[NSObject:AnyObject] = [:]

    static let shared = SongQuery()
    
    
//    func fetchMP3Info() {
//
//        let playerItem = AVPlayerItem(url: url as URL)
//        print(url.path!)
//
//        let metadataList = playerItem.asset.metadata
//        for item in metadataList {
//            if item.commonKey != nil && item.value != nil {
//                if item.commonKey?.rawValue ?? "No Title"  == "title" {
//                    print(item.stringValue)
//                    nowPlayingInfo[MPMediaItemPropertyTitle as NSObject] = item.stringValue as AnyObject?
//                }
//                if item.commonKey?.rawValue ?? "No type"   == "type" {
//                    print(item.stringValue)
//                    nowPlayingInfo[MPMediaItemPropertyGenre as NSObject] = item.stringValue as AnyObject?
//                }
//                if item.commonKey?.rawValue ?? "No album Name"  == "albumName" {
//                    print(item.stringValue)
//                    nowPlayingInfo[MPMediaItemPropertyAlbumTitle as NSObject] = item.stringValue as AnyObject?
//                }
//                if item.commonKey?.rawValue ?? "No artist"   == "artist" {
//                    print(item.stringValue)
//                    nowPlayingInfo[MPMediaItemPropertyArtist as NSObject] = item.stringValue as AnyObject?
//                }
//                if item.commonKey?.rawValue ?? "No artwork"  == "artwork" {
//                    if let image = UIImage(data: (item.value as! NSData) as Data) {
//                        nowPlayingInfo[MPMediaItemPropertyArtwork as NSObject] = MPMediaItemArtwork(image: image)
//                        print(image.description)
//                    }
//                }
//            }
//        }
//        audioInfo.nowPlayingInfo = nowPlayingInfo
//
//    }

    
    
//    func getM4aAudioDetails(afile: URL) {
//
////        let song = Song(albumTitle: "", artistName: "", songTitle: "", songId: 1)
//            let avasset = AVAsset(url: afile as URL) as AVAsset
//            let metadata = avasset.metadata(forFormat: AVMetadataFormat.iTunesMetadata)
//            let cmetadata = avasset.commonMetadata
//
//            let titleItems = AVMetadataItem.metadataItems(from: metadata, withKey: "©nam", keySpace: AVMetadataKeySpace(rawValue: "itsk"))
//            if let data = titleItems.first, let title = data.stringValue {
////                song.title = title
//                print("title :",title)
//            } else {
//                
//            }
//
//            let artistItems = AVMetadataItem.metadataItems(from: metadata, withKey: "©ART", keySpace: AVMetadataKeySpace(rawValue: "itsk"))
//            if let data = artistItems.first, let artist = data.stringValue {
////                song.artist = artist
//                print("artist :",artist)
//            } else {
//                
//            }
//
//            let albumItems = AVMetadataItem.metadataItems(from: metadata, withKey: "©alb", keySpace: AVMetadataKeySpace(rawValue: "itsk"))
//            if let data = albumItems.first, let album = data.stringValue {
////                song.album = album
//                print("album :",album)
//            } else {
//                
//            }
//
//            let trackItems = AVMetadataItem.metadataItems(from: metadata, withKey: "trkn", keySpace: AVMetadataKeySpace(rawValue: "itsk"))
//            if let data = trackItems.first, let trackString = data.stringValue {
//                
//                print("trackString :",trackString)
////                song.track = Int64(trackString)!
////                print("Track: \(song.track)")
//            }
//
//            let artworkItems = AVMetadataItem.metadataItems(from: cmetadata, filteredByIdentifier: .commonIdentifierArtwork)
//            if let artworkItem = artworkItems.first {
//                if let imageData = artworkItem.dataValue {
//                    //let image = NSImage(data: imageData)
////                    song.artwork = imageData as Data
//                    //print("image found")
//                }
//            }
//            
////            print("song title: \(song.title)")
////            print("song artist: \(song.artist)")
////            print("song name: \(song.album)")
////            print("song track: \(song.track)")
//        }
    
    

    
}
