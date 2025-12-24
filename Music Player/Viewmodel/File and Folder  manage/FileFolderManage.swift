//
//  FileFolderManage.swift
//  Music Player
//
//  Created by ajayprasanth on 02/11/23.
//

import UIKit

class FileFolderManage: NSObject {

    static let sharedInstance = FileFolderManage()

    var pdfFiles: [URL] = []
    let documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    
    
    func videoFile() {
        ALLFOLDERNAME = []
        ALLFOLDER = []
        let documentDirectoryPath:String = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
        let myFilesPath = "\(documentDirectoryPath)/"
        let filemanager = FileManager.default
        let files = filemanager.enumerator(atPath: myFilesPath)
                        
        while let file = files?.nextObject() {
            
            let VideoArray = (file as! String).components(separatedBy: ".")
            if  ALLAUDIOFORMAT.contains(".\(VideoArray[VideoArray.count-1])") {
                let pathAry = (file as! String).components(separatedBy: "/")
                
                if !ALLFOLDERNAME.contains(pathAry.count == 1 ? "Document":pathAry[pathAry.count-2]) {
                    ALLFOLDERNAME.append(pathAry.count == 1 ? "Document":pathAry[pathAry.count-2])
                    ALLFOLDER.append((file as! String).replacingOccurrences(of: pathAry[pathAry.count-1], with: ""))
                } 
            }
            
            if (file as! String).contains(".mp3") {
                let urlstring   = "\(documentsUrl.path)/\(file as! String)"
                ALLFILES.append(URL(fileURLWithPath: urlstring))
            }
        }
        
        
    }
    
     
    
    
    
    static func getSignatureListUrl(FolderNAme: String) -> Array<URL> {
        var pdfFiles:Array<URL> = []

        let documentsUrl =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent("\(FolderNAme)")
        
        let directoryContents = try! FileManager.default.contentsOfDirectory(at: documentsUrl!, includingPropertiesForKeys: nil)
                
        
        pdfFiles = directoryContents.filter{ ($0.pathExtension == "aa") || ($0.pathExtension == "aac") || ($0.pathExtension == "aax") || ($0.pathExtension == "act") || ($0.pathExtension == "aiff") || ($0.pathExtension == "alac") || ($0.pathExtension == "amr") || ($0.pathExtension == "ape") || ($0.pathExtension == "au") || ($0.pathExtension == "awb") || ($0.pathExtension == "dss") || ($0.pathExtension == "dvf") || ($0.pathExtension == "flac") || ($0.pathExtension == "gsm") || ($0.pathExtension == "iklax") || ($0.pathExtension == "ivs") || ($0.pathExtension == "m4a") || ($0.pathExtension == "m4b") || ($0.pathExtension == "m4r") || ($0.pathExtension == "m4p") || ($0.pathExtension == "mmf") || ($0.pathExtension == "movpkg") || ($0.pathExtension == "mp3") || ($0.pathExtension == "mpc") || ($0.pathExtension == "msv") || ($0.pathExtension == "nmf") || ($0.pathExtension == "ogg") || ($0.pathExtension == "oga") || ($0.pathExtension == "mogg") || ($0.pathExtension == "opus") || ($0.pathExtension == "ra ") || ($0.pathExtension == "rm") || ($0.pathExtension == "raw") || ($0.pathExtension == "rf64") || ($0.pathExtension == "sln") || ($0.pathExtension == "tta") || ($0.pathExtension == "voc") || ($0.pathExtension == "vox") || ($0.pathExtension == "wav") || ($0.pathExtension == "wma") || ($0.pathExtension == "wv") || ($0.pathExtension == "webm") || ($0.pathExtension == "8svx") || ($0.pathExtension == "cda")}

        
        
        return pdfFiles
    }
    
    
    
    
    
    
    
    
    func getDataList() -> [URL] {
         
               do {
                   let directoryContents = try FileManager.default.contentsOfDirectory(at: documentsUrl, includingPropertiesForKeys: nil)
                   self.pdfFiles = directoryContents
               } catch {
                   print(error)
            }
        
        return self.pdfFiles
    }
    
    
}
