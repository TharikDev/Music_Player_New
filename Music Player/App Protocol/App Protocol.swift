//
//  App Protocol.swift
//  Music Player
//
//  Created by ajayprasanth on 21/02/24.
//

import UIKit

class App_Protocol: NSObject {
    static var delegateBG: BGViewFucns?
    static var delegatePlayer: PlayerFunc?
    static var delegatePlayerPopFuncs: PlayerPopFuncs?
    static var delegateHomeFuncs: HomeFuncs?
    static var delegateSleepProtocol: SleepProtocol?
    static var delegateSetting: SettingProtocol?
    static var delegateFolder: FolderProtocol?
    static var delegateAppRefresh: AppRefreshProtocol?
    static var delegateAppMenu: AppMenuProtocol?
    
    
}


protocol AppMenuProtocol {
    func RefreshApp()
}


protocol AppRefreshProtocol {
    func AppRefreshInit()
    func AppRefreshStop()
}


protocol BGViewFucns {
    func setup()
    
}

protocol PlayerFunc {
    func PlaySelected(index:Int,selectedItem:Int,ListedSongInfo: [SongInfo])
    func PlaySelectedUpdate(index:Int)
    func Previous_Act()
    func Next_Action()
    func resetPlayer()
    func UpdatePlayer()
    func minimisePlayer()
    func minimisePlayerAndReset()
    func MaximisePlayer()
    func playVu()
    func ReSet(index:Int)
    
    func ReloadMiniplayer()
    func PlayerUpdate()
    func RemoveBottomPlayer()
    func DidLoadImage()
    func ColorReload()
}


protocol PlayerPopFuncs {
    func NextANDprevious_Action(Index:Int)
    func Refresh(AudioIndex:Int)
    func RepeatSong(AudioIntex :Int)
    func UpdatePlayer()
    func ReSet(AudioIndex:Int)
    func InitImageStatus()
    func InitISpeedStatus()
    func SleepPopup()
    func SleepTimerCancel()
    
    func playerUpdate()
}


protocol HomeFuncs {
    func RefreshFavs()
    func search_Call()
    func reloadTable()
    func Verifypay()
    func Mp3List(Intex:Int)
    func PermissionCall() 
}


protocol SleepProtocol {
    func AlertTimeRefresh(Time:Int)
}

protocol SettingProtocol {
    func RefreshTable()
    func ImageCalleryNavigation(category_id:String,Gallerytitle:String)
    
    func WallpaperNavigate_Action()
    func QuotesNavigate_Action()
    func setColor()
    func Preview(imageData:Data)
    
}


protocol FolderProtocol {
    func FavSongsReload()
}

