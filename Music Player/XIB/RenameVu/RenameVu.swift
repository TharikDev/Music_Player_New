//
//  RenameVu.swift
//  Music Player
//
//  Created by ajayprasanth on 11/12/24.
//

import UIKit

class RenameVu: UIView {
 
    @IBOutlet weak var RenameTxt:UITextField!
    
    var sourceVu:PreviewMp3ViewController!
    let fileManager = FileManager.default
    
    
    override func draw(_ rect: CGRect) {
        print("self.sourceVu.Filename.text! :",self.sourceVu.Filename.text!)
        self.RenameTxt.text = self.sourceVu.Filename.text!
        self.RenameTxt.becomeFirstResponder()
        
    }
    
    
    
    @IBAction func Save_Action(_ sender: Any) {
        if !RenameTxt.text!.isEmpty {
            if let currentFileURL = self.sourceVu.musicURL {
                let newFileURL = URL(fileURLWithPath: currentFileURL.path.replacingOccurrences(of: currentFileURL.lastPathComponent, with: "\(self.RenameTxt.text!).\(currentFileURL.pathExtension)"))
                
                // ===== BUG 15 FIX: MP3 Cutter rename - popup overlapping with toast =====
                // OLD BUGGY CODE - SaveSongs called immediately while popup still visible:
                // self.sourceVu.SaveSongs(fileNameStr: self.RenameTxt.text!)
                // (Popup remained visible causing toast to appear behind it)
                //
                // NEW FIXED CODE - Dismiss popup first, then save:
                self.removeFromSuperview()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    self.sourceVu.SaveSongs(fileNameStr: self.RenameTxt.text!)
                }
 
                
                
//                OLD COMMENTED CODE - manual file move (now using SaveSongs):
//                do {
//                    try FileManager.default.moveItem(at: currentFileURL, to: newFileURL)
//                    DispatchQueue.main.async {
//                        let fileURL = Player.sharedInstance.playinfo(Url: newFileURL)
//                        self.sourceVu.SetSongInfo(AudioInfo: fileURL)
//                        self.sourceVu.view.makeToast("Name Changed", duration: 2.0, position: .bottom)
//                        self.removeFromSuperview()
//                    }
//                } catch {
//                    print("Error renaming file: \(error.localizedDescription)")
//                }
            }
        } else {
            DispatchQueue.main.async {
                self.makeToast("Enter name", duration: 2.0, position: .bottom)
            }
        }
    }
    
    
    
    @IBAction func Cancel_Action(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    
    
    

}
