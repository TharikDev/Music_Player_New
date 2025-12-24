//
//  GetSongFromLibraty.swift
//  Music Player
//
//  Created by ajayprasanth on 17/05/24.
//

import UIKit
import MediaPlayer

class GetSongFromLibraty: NSObject {
 static let shared = GetSongFromLibraty()
    
    func export(SongInfo:SongInfo, completionHandler: @escaping (_ fileURL: URL?, _ error: Error?) -> ()) {
        let asset = AVURLAsset(url: SongInfo.SongURL)
        guard let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            completionHandler(nil, ExportError.unableToCreateExporter)
            return
        }

        let fileURL = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(SongInfo.AudioTitle)
            .appendingPathExtension("m4a")

        exporter.outputURL = fileURL
        exporter.outputFileType = .m4a   //"com.apple.m4a-audio"

        exporter.exportAsynchronously {
            if exporter.status == .completed {
                completionHandler(fileURL, nil)
            } else {
                completionHandler(nil, exporter.error)
            }
        }
    }

    enum ExportError: Error {
        case unableToCreateExporter
    }
    
    
    
    func exportAsset(asset:AVURLAsset, fileName:String,start:Int64, end:Int64, completionHandler: @escaping (_ fileURL: URL?, _ error: Error?) -> ()) {
        
//        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
//        let trimmedAudioFileURL = documentsDirectory.appendingPathComponent("MP3Cutter/\(fileName).m4r")
        

        let fileURL = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("\(fileName).m4r")
        
        
        let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A)
        exporter!.outputFileType = AVFileType.m4a
        exporter!.outputURL = fileURL

        let duration = CMTimeGetSeconds(asset.duration)
        if (end < 5) {
            print("sound is not long enough")
            return
        }
        // e.g. the first 5 seconds
        let startTime = CMTimeMake(value: start, timescale: 1)
        let stopTime = CMTimeMake(value: end, timescale: 1)
        
        let exportTimeRange = CMTimeRangeFromTimeToTime(start: startTime, end: stopTime)
        exporter!.timeRange = exportTimeRange


        // do it
        exporter!.exportAsynchronously(completionHandler: {
            switch exporter!.status {
            case  AVAssetExportSession.Status.failed:
                print("export failed \(exporter!.error!)")
            case AVAssetExportSession.Status.cancelled:
                print("export cancelled \(exporter!.error!)")
            default:
                completionHandler(exporter?.outputURL, nil)
            }
        })
    }
    
    
    
    
//    func exportAsset(fileName:String,start:Int64, end:Int64) {
//        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
//        let trimmedSoundFileURL = documentsDirectory.appendingPathComponent(fileName)
//        let asset = AVURLAsset(url: trimmedSoundFileURL)
//        
//        
//        let filemanager = FileManager.default
//        if filemanager.fileExists(atPath: trimmedSoundFileURL.absoluteString) {
//            print("sound exists")
//        }
//
//        
//        let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A)
//        exporter!.outputFileType = AVFileType.m4a
//        exporter!.outputURL = trimmedSoundFileURL
//
//        let duration = CMTimeGetSeconds(asset.duration)
//        if (end < 5) {
//            print("sound is not long enough")
//            return
//        }
//        // e.g. the first 5 seconds
//        let startTime = CMTimeMake(value: start, timescale: 1)
//        let stopTime = CMTimeMake(value: end, timescale: 1)
//        
//        let exportTimeRange = CMTimeRangeFromTimeToTime(start: startTime, end: stopTime)
//        exporter!.timeRange = exportTimeRange
//
//
//        // do it
//        exporter!.exportAsynchronously(completionHandler: {
//            switch exporter!.status {
//            case  AVAssetExportSession.Status.failed:
//                print("export failed \(exporter!.error!)")
//            case AVAssetExportSession.Status.cancelled:
//                print("export cancelled \(exporter!.error!)")
//            default:
//                print("export complete")
//            }
//        })
//    }
    
    
    
    
}
