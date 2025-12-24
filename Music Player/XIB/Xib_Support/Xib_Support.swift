//
//  Xib_Support.swift
//  Music Player
//
//  Created by ajayprasanth on 29/07/21.
//


import UIKit

class Xib_Support: NSObject {

    
    weak var PlaylistXIB: CreatePlaylist?
    weak var AddPlayListXIB: PlayList?
    weak var SleepTimerXIB: SleepTimer?
    weak var SpeedXIB: Speed?
    weak var ChooseThemeXIB: ChooseTheme?
    weak var SleeptimerAlertXIB: SleeptimerAlert?
    weak var PermissionPopupXIB: PermissionPopup?
    weak var PermissionDeniedPopupXIB: PermissionDeniedPopup?
    weak var MenuVuPopupXIB: MenuVu?
    weak var AdViewXIB: TestAdView?
    weak var BGImageViewXIB: BGImageView?
    weak var subscriptionInfoXIB: subscriptionInfo?
    weak var ResetXInfoXIB: Reset?
    weak var Alert_VuXIB: Alert_Vu?
    weak var AdFree_VuXIB: AdFreeVu?
    weak var FeedbackPopup_VuXIB: FeedbackPopup?
    weak var AfterRaiings_VuXIB: AfterRaiings?
    weak var PopupFeedback_VuXIB: PopupFeedback?
    weak var Rename_VuXIB: RenameVu?
    weak var Survey_VuXIB: SurveyView?
    
    
    
    
    
    // MARK: - Rename View XIB
    @objc func Survey_VuXIBunc(SourceVu:HomeViewController) {
        self.Survey_VuXIB?.removeFromSuperview()
        self.Survey_VuXIB = SurveyView.fromNib(named: "SurveyView")
        self.Survey_VuXIB!.frame = UIScreen.main.bounds
        self.Survey_VuXIB!.SourceVu = SourceVu
        self.Survey_VuXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        SourceVu.view.addSubview(self.Survey_VuXIB!)
    }

    
    
    // MARK: - Rename View XIB
    @objc func Rename_VuXIBFunc(sourceVu:PreviewMp3ViewController) {
        self.Rename_VuXIB?.removeFromSuperview()
        self.Rename_VuXIB = RenameVu.fromNib(named: "RenameVu")
        self.Rename_VuXIB?.sourceVu = sourceVu
        self.Rename_VuXIB!.frame = UIScreen.main.bounds
        self.Rename_VuXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sourceVu.view.addSubview(self.Rename_VuXIB!)
    }
        
    
    
    
    // MARK: - Feedback Popup View XIB
    @objc func FeedbackPopup_VuXIBVu(sourceVu:PlayerMainViewController) {
        self.FeedbackPopup_VuXIB?.removeFromSuperview()
        self.FeedbackPopup_VuXIB = FeedbackPopup.fromNib(named: "FeedbackPopup")
        self.FeedbackPopup_VuXIB!.sourceVu = sourceVu
        self.FeedbackPopup_VuXIB!.frame = UIScreen.main.bounds
        self.FeedbackPopup_VuXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sourceVu.view.addSubview(self.FeedbackPopup_VuXIB!)
    }
    
    // MARK: - After Raitngs view XIB
    @objc func AfterRaiings_VuXIBVu(sourceVu:PlayerMainViewController) {
        self.AfterRaiings_VuXIB?.removeFromSuperview()
        self.AfterRaiings_VuXIB = AfterRaiings.fromNib(named: "AfterRaiings")
        self.AfterRaiings_VuXIB!.frame = UIScreen.main.bounds
        self.AfterRaiings_VuXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sourceVu.view.addSubview(self.AfterRaiings_VuXIB!)
    }
    
    
    // MARK: - Popup Feedback View XIB
    @objc func PopupFeedback_VuXIBVu(sourceVu:PlayerMainViewController) {
        self.PopupFeedback_VuXIB?.removeFromSuperview()
        self.PopupFeedback_VuXIB = PopupFeedback.fromNib(named: "PopupFeedback")
        self.PopupFeedback_VuXIB!.sourceVu = sourceVu
        self.PopupFeedback_VuXIB!.frame = UIScreen.main.bounds
        self.PopupFeedback_VuXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sourceVu.view.addSubview(self.PopupFeedback_VuXIB!)
    }
    
    
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    
    // MARK: - AdFree View Popup XIB
    @objc func AdFreeVu_PopupXIBVu(sourceVu:PlayerMainViewController) {
        self.AdFree_VuXIB?.removeFromSuperview()
        self.AdFree_VuXIB = AdFreeVu.fromNib(named: "AdFreeVu")
        self.AdFree_VuXIB!.sourceVu = sourceVu
        self.AdFree_VuXIB!.frame = UIScreen.main.bounds
        self.AdFree_VuXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sourceVu.view.addSubview(self.AdFree_VuXIB!)
    }
    
    
    
    
    
    // MARK: - Alert Popup XIB Vu
    @objc func Alert_Vu_PopupXIBVu(sourceVu:ThemeViewController) {
        self.Alert_VuXIB?.removeFromSuperview()
        self.Alert_VuXIB = Alert_Vu.fromNib(named: "Alert_Vu")
        self.Alert_VuXIB!.sourceVu = sourceVu
        self.Alert_VuXIB!.frame = UIScreen.main.bounds
        self.Alert_VuXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sourceVu.view.addSubview(self.Alert_VuXIB!)
    }
    
    
    
    
    // MARK: - Subscription Info XIB
    @objc func ResetXInfo_PopupXIBVu(sourceVu:UIViewController) {
        self.ResetXInfoXIB?.removeFromSuperview()
        self.ResetXInfoXIB = Reset.fromNib(named: "Reset")
        self.ResetXInfoXIB!.SourceVu = sourceVu
        self.ResetXInfoXIB!.frame = UIScreen.main.bounds
        self.ResetXInfoXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sourceVu.view.addSubview(self.ResetXInfoXIB!)
    }
    
    
    
    // MARK: - Subscription Info XIB
    @objc func subscriptionInfo_PopupXIBVu(MainVu:UIView) {
        self.subscriptionInfoXIB?.removeFromSuperview()
        self.subscriptionInfoXIB = subscriptionInfo.fromNib(named: "subscriptionInfo")
        self.subscriptionInfoXIB!.frame = MainVu.bounds
        self.subscriptionInfoXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.addSubview(self.subscriptionInfoXIB!)
    }
    
    
    
    
    
    
    // MARK: - Highlite Popup Xib
    @objc func BGImageView_PopupXIBVu(MainVu:UIView) {
        self.BGImageViewXIB?.removeFromSuperview()
        self.BGImageViewXIB = BGImageView.fromNib(named: "BGImageView")
        self.BGImageViewXIB!.frame = MainVu.bounds
        self.BGImageViewXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.addSubview(self.BGImageViewXIB!)
        MainVu.sendSubviewToBack(self.BGImageViewXIB!)
    }
    
    
    
    
    
    // MARK: - Highlite Popup Xib
    @objc func TestAdView_PopupXIBVu(MainVu:UIView, SourceVc:UIViewController) {
        self.AdViewXIB = TestAdView.fromNib(named: "TestAdView")
        self.AdViewXIB!.frame = MainVu.bounds
        self.AdViewXIB!.SourceVc = SourceVc
        self.AdViewXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.addSubview(self.AdViewXIB!)
    }
    
    
    
    
    
    // MARK: - Menu Vu Popup XIB
    @objc func MenuVuPopupXIBPreView(MainVu:UIViewController) {
        self.MenuVuPopupXIB = MenuVu.fromNib(named: "MenuVu")
        self.MenuVuPopupXIB!.frame = MainVu.view.bounds
        self.MenuVuPopupXIB!.MainView = MainVu
        self.MenuVuPopupXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.view.addSubview(self.MenuVuPopupXIB!)
    }
    
    
    
    
    // MARK: - Add Text Xib
//    @objc func PermissionDeniedPopupXIBPreView(MainVu:UIViewController) {
//        self.PermissionDeniedPopupXIB = PermissionDeniedPopup.fromNib(named: "PermissionDeniedPopup")
//        self.PermissionDeniedPopupXIB!.frame = MainVu.view.bounds
//        self.PermissionDeniedPopupXIB!.MainView = MainVu
//        self.PermissionDeniedPopupXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
//        MainVu.view.addSubview(self.PermissionDeniedPopupXIB!)
//    }
    
    
    
    
    
    
    // MARK: - Add Text Xib
    @objc func PermissionPopupXIBPreView(MainVu:UIViewController) {
        self.PermissionPopupXIB = PermissionPopup.fromNib(named: "PermissionPopup")
        self.PermissionPopupXIB!.frame = MainVu.view.bounds
        self.PermissionPopupXIB!.MainView = MainVu
        self.PermissionPopupXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.view.addSubview(self.PermissionPopupXIB!)
    }
    
    
    
    
    
    
    
    // MARK: - Add Text Xib
    @objc func SpeedXIBPreView(MainVu:UIViewController) {
        self.SpeedXIB = Speed.fromNib(named: "Speed")
        self.SpeedXIB!.frame = MainVu.view.bounds
        self.SpeedXIB!.MainView = MainVu
        self.SpeedXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.view.addSubview(self.SpeedXIB!)
    }
    
    
    // MARK: - Add Text Xib
    @objc func ChooseThemeXIBPreView(MainVu:SettingsViewController) {
        self.ChooseThemeXIB = ChooseTheme.fromNib(named: "ChooseTheme")
        self.ChooseThemeXIB!.frame = MainVu.view.bounds
        self.ChooseThemeXIB!.MainView = MainVu
        self.ChooseThemeXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.view.addSubview(self.ChooseThemeXIB!)
    }
    
    
    // MARK: - Add Text Xib
    @objc func SleeptimerAlertXIBPreView(MainVu:UIViewController) {
        self.SleeptimerAlertXIB = SleeptimerAlert.fromNib(named: "SleeptimerAlert")
        self.SleeptimerAlertXIB!.frame = MainVu.view.bounds
//        self.SleeptimerAlertXIB!.MainView = MainVu
        self.SleeptimerAlertXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.view.addSubview(self.SleeptimerAlertXIB!)
    }
    
    
    
  
    
    
    // MARK: - Add Text Xib
    @objc func PlaylistXIBPreView(MainVu:UIView, SourceVc:PlayListViewController, Rename:Bool = false, PlistName:String = "") {
        self.PlaylistXIB = CreatePlaylist.fromNib(named: "CreatePlaylist")
        self.PlaylistXIB!.frame = MainVu.bounds
        self.PlaylistXIB!.PlayerSourceVU = SourceVc
        self.PlaylistXIB!.Rename = Rename
        self.PlaylistXIB!.PlistName = PlistName
        self.PlaylistXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.addSubview(self.PlaylistXIB!)
    }


    
    
    // MARK: - Add Text Xib
    @objc func SleepTimerXIBPreView(MainVu:UIViewController, settingTimerstatus: Bool = false) {
        self.SleepTimerXIB = SleepTimer.fromNib(named: "SleepTimer")
        self.SleepTimerXIB!.frame = MainVu.view.bounds
        self.SleepTimerXIB!.MainView = MainVu
        self.SleepTimerXIB!.Is_Setting = settingTimerstatus
        self.SleepTimerXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.view.addSubview(self.SleepTimerXIB!)
    }
    
    
    
//    weak var SpeedXIB: Speed?
    
    
    
    // MARK: - Add Text Xib
    @objc func AddPlayListXIBPreView(MainVu:UIViewController, Path:String) {
        self.AddPlayListXIB = PlayList.fromNib(named: "PlayList")
        self.AddPlayListXIB!.frame = MainVu.view.bounds
        self.AddPlayListXIB!.SongPath = Path
        self.AddPlayListXIB!.MainView = MainVu
        self.AddPlayListXIB!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        MainVu.view.addSubview(self.AddPlayListXIB!)
    }
    
    
        
    
 
    
    
    

    
    
}
