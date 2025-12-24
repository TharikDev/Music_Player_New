//
//  CreatePlaylist.swift
//  Music Player
//
//  Created by ajayprasanth on 01/02/24.
//

import UIKit

class CreatePlaylist: UIView {

    var PlayerSourceVU:PlayListViewController!
//    var PlayList:PlaylistName = PlaylistName()
    var Rename:Bool = false
     
    @IBOutlet weak var PlayListName: UITextField!
    var PlaylistName: [String] = []
    var PlistName:String = ""

    
    override func draw(_ rect: CGRect) {
        self.PlaylistName = CoreDataModel.sharedInstance.AllPlayListName(entity: CDPlaylist).map({$0.name!})
        PlayListName.text = self.PlistName
    }
    

    
    @IBAction func Cancel_Action(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    @IBAction func Add_Action(_ sender: Any) {
        self.Add_Playlist()
    }
    
    
    
}




extension CreatePlaylist: UITextFieldDelegate {
    private func textFieldShouldReturn(textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        self.Add_Playlist()
        return true
    }
    
    
    func Add_Playlist() {
                
        if self.PlayListName.text! == "" {
            self.makeToast("Enter playlist name", duration: 2.0, position: .center)
        } else if self.PlaylistName.contains(self.PlayListName.text!) || self.PlayListName.text! == "Favourite Songs" {
            self.removeFromSuperview()
            (UIApplication.shared.keyWindow?.rootViewController)!.view.makeToast("Playlist Already Exist", duration: 2.0, position: .center)
        } else {
            DispatchQueue.main.async {
                if self.Rename && self.PlistName != "" {
                    DispatchQueue.main.async {
                        CoreDataModel.sharedInstance.RenamePlayList(CDAllPlayList, listName: self.PlistName, Rename: self.PlayListName.text!, completion: {_ in
                            CoreDataModel.sharedInstance.InsertPlayList(CDPlaylist, PlayList: self.PlayListName.text!)
                            CoreDataModel.sharedInstance.DeletePlist(entity: CDPlaylist, PlistName: self.PlistName)
                            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.2) {
                                self.PlayerSourceVU.InitList()
                                self.PlayerSourceVU.view.makeToast("Playlist Renamed successfully", duration: 2.0, position: .center)
                            }
                        })
                    }
                } else {
                    CoreDataModel.sharedInstance.InsertPlayList(CDPlaylist, PlayList: self.PlayListName.text!)
                    self.PlayerSourceVU.AddSongs(PlaylistName: self.PlayListName.text!)
                    
                    DispatchQueue.main.async {
                        (UIApplication.shared.keyWindow?.rootViewController)!.view.makeToast("Playlist Added", duration: 2.0, position: .center)
                        self.PlayerSourceVU.InitList()
                    }
                }
                self.removeFromSuperview()
            }
        }
    }
}



