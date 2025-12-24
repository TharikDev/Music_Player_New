//
//  SettingsViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 29/01/24.
//

import UIKit
import StoreKit


class SettingsViewController: UIViewController, SettingProtocol {

    
    
    var dismissTransition: UIViewControllerAnimatedTransitioning?
    var SettingsCell: SettingsTableCell?
    
    
    @IBOutlet weak var SettingtTable: UITableView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        App_Protocol.delegateSetting = self
//
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.9)
//        Xib_Support().BGImageView_PopupXIBVu(MainVu: self.view)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        UIView.animate(withDuration: 0.2, animations: {
            self.view.backgroundColor = UIColor.clear
        })
                
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
//        App_Protocol.delegatePlayer?.minimisePlayer()
        DispatchQueue.main.async {
            self.SettingtTable.reloadData()
        }
    }

    
    
    
    @IBAction func Back(_ sender: Any) {
//        App_Protocol.delegatePlayer?.MaximisePlayer()
        navigationController?.popViewController(animated: true)
    }
    
    
    func RefreshTable() {
        DispatchQueue.main.async {
            self.SettingtTable.reloadData()
            
        }
    }
    
    
    func setColor() {
        DispatchQueue.main.async {
            self.SettingtTable.reloadData()
        }

    }
    

    func WallpaperNavigate_Action() {
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "ImageCatagoryViewController") as! ImageCatagoryViewController
            vc.category = wallpaper_cat_id
            vc.TitleTxt = "Wallpapers"
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func QuotesNavigate_Action() {
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "ImageCatagoryViewController") as! ImageCatagoryViewController
            vc.category = quote_Id
            vc.TitleTxt = "Quotes"
        self.navigationController?.pushViewController(vc, animated: true)
    }
    

    
}


// var SettingsCell: SettingsTableCell?
extension SettingsViewController: UITableViewDelegate, UITableViewDataSource {
    
    // MARK:- Tableview Delegate
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 170
        } else {
            return 60
        }
    }
    
  
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 13
    }
    
      func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
          if section == 0 || section == 5 {
              return 0
          } else {
              return 1
          }
      }
    
    
    

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
      {
                    
          switch (indexPath.section) {
          
          case 0:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Pro Version") as! SettingsTableCell?)
              
              return self.SettingsCell!
              
          case 1:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Notification") as! SettingsTableCell?)
               
              self.SettingsCell!.NotificationSwitch.switchStyle()
              self.SettingsCell!.NotificationSwitch.isOn = UserDefaults.standard.bool(forKey: "NotificationEnable")
              self.SettingsCell!.NotificationSwitch.addTarget(self, action: #selector(NotificationChanged), for: UIControl.Event.valueChanged)
              
              return self.SettingsCell!
              
          case 2:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Theme") as! SettingsTableCell?)
              self.SettingsCell!.ThemeVu.backgroundColor = UserDefaults.standard.color(forKey: "PrimaryColor") ?? UIColor(red: 220.0 / 255.0, green: 56.0 / 255.0, blue: 113.0 / 255.0, alpha: 1.0)
              return self.SettingsCell!
              
          case 3:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Reset") as! SettingsTableCell?)
              return self.SettingsCell!
              
          case 4: // hide
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Sleep-timer") as! SettingsTableCell?)
              self.SettingsCell!.SleepTimeSwitch.switchStyle()
              
              if UserDefaults.standard.double(forKey: "SavedSleepTime") == 0 {
                  UserDefaults.standard.setValue(15*60, forKey: "SavedSleepTime")
              }
               
              
              self.SettingsCell!.SleepTimeSwitch.isOn = UserDefaults.standard.bool(forKey: "SleepSwitch")
              self.SettingsCell!.SleepTimeLbl.text = "\(Int(UserDefaults.standard.double(forKey: "SavedSleepTime")/60)) min"
              self.SettingsCell!.SleepTimeSwitch.addTarget(self, action: #selector(switchChanged), for: UIControl.Event.valueChanged)
              
              
              return self.SettingsCell!
              
          case 5: // hide
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Get pro version") as! SettingsTableCell?)
              return self.SettingsCell!
              
          case 6:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Rate us") as! SettingsTableCell?)
              return self.SettingsCell!
              
          case 7:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Share") as! SettingsTableCell?)
              return self.SettingsCell!
              
          case 8:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Feedback") as! SettingsTableCell?)
              return self.SettingsCell!
              
          case 9:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "More Apps") as! SettingsTableCell?)
              return self.SettingsCell!
              
          case 10:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Survey") as! SettingsTableCell?)
              return self.SettingsCell!
              
          case 11:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "Terms") as! SettingsTableCell?)
              return self.SettingsCell!
              
          case 12:
              self.SettingsCell = (self.SettingtTable.dequeueReusableCell(withIdentifier: "policy") as! SettingsTableCell?)
              return self.SettingsCell!

          default: break
          }
          
          return self.SettingsCell!
      }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        switch indexPath.section {
        case 2:
//            Xib_Support().ChooseThemeXIBPreView(MainVu: self)
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "ThemeViewController") as! ThemeViewController
                vc.SourceVC = self
                vc.modalPresentationStyle = .overCurrentContext
                vc.modalTransitionStyle = .crossDissolve
            self.present(vc, animated: true, completion: nil)
        
            break
        case 3:
            Xib_Support().ResetXInfo_PopupXIBVu(sourceVu: self)
        case 4:
            Xib_Support().SleepTimerXIBPreView(MainVu: self, settingTimerstatus: true)//  UserDefaults.standard.setValue(false, forKey: "SleepSwitch")
        case 5:
               if NetworkManager.sharedInstance.isConnectedToInternet() {
                    let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SubscriptionViewController") as! SubscriptionViewController
                    self.navigationController?.pushViewController(vc, animated: true)
                } else {
                    DispatchQueue.main.async {
                        self.view.makeToast("No internet connection", duration: 2.0, position: .center)
                    }
                } 
            break
        case 6:
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                  SKStoreReviewController.requestReviewInCurrentScene()
            } else {
                DispatchQueue.main.async {
                    self.view.makeToast("No internet connection", duration: 2.0, position: .center)
                }
            }
        case 7:
            self.sharedTxt()
        case 8:
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "FeedbackViewController") as! FeedbackViewController
                  self.navigationController?.pushViewController(vc, animated: true)
            } else {
                DispatchQueue.main.async {
                    self.view.makeToast("No internet connection", duration: 2.0, position: .center)
                }
            }
        case 9:
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                if CoreDataModel.sharedInstance.GetAppImageSave(entity: CDMoreAppApi).count > 0 {
                    let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "MoreAppsViewController") as! MoreAppsViewController
                    self.navigationController?.pushViewController(vc, animated: true)
                } else {
                    UIApplication.shared.open(URL(string: moreLink)!)
                }
            } else {
                DispatchQueue.main.async {
                    self.view.makeToast("No internet connection", duration: 2.0, position: .center)
                }
            }
        
        case 10:
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "Survey_FormViewController") as! Survey_FormViewController
                    self.navigationController?.pushViewController(vc, animated: true)
            } else {
                DispatchQueue.main.async {
                    self.view.makeToast("No internet connection", duration: 2.0, position: .center)
                }
            }
        case 11:
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                    UIApplication.shared.open(URL(string: TermsURL)!)
            } else {
                DispatchQueue.main.async {
                    self.view.makeToast("No internet connection", duration: 2.0, position: .center)
                }
            }
        case 12:
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                    UIApplication.shared.open(URL(string: PrivacyURL)!)
            } else {
                DispatchQueue.main.async {
                    self.view.makeToast("No internet connection", duration: 2.0, position: .center)
                }
            }
        default:
            break
        }
    }

    
    
    @objc func Pay_Action(sender: UIButton!) {
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            print(" Get pro version ")
        } else {
            DispatchQueue.main.async {
                self.view.makeToast("No internet connection", duration: 2.0, position: .center)
            }
        }
    }
    
    
    
    func sharedTxt() {
        let shareTxt = "Hey Music Explorer! Time to amplify the joy. Your playlist, your vibe – share the app with friends and let the music connect us all! Play more songs @ \(APP_LINK)"
        let activityViewController = UIActivityViewController(activityItems: [shareTxt], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop, UIActivity.ActivityType.postToFacebook ]
        
        activityViewController.popoverPresentationController?.sourceRect = self.view.bounds
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.maxY, width: 0, height: 0)
        
        self.present(activityViewController, animated: true, completion: nil)
        activityViewController.completionWithItemsHandler = { activity, success, items, error in
            FileManager.default.clearTmpDirectory()
        }
    }
    
    
    
    @objc func NotificationChanged(mySwitch: UISwitch) {
        if mySwitch.isOn {
            NotificationConfig.shared.initNotification()
            UserDefaults.standard.setValue(true, forKey: "NotificationEnable")
        } else {
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
            UserDefaults.standard.setValue(false, forKey: "NotificationEnable")
        }
    }
    
    
    
    @objc func switchChanged(mySwitch: UISwitch) {
        if mySwitch.isOn {
            SleepTime.sharedInstance.startOtpTimer()
            SleepSwitch = true
            UserDefaults.standard.setValue(true, forKey: "SleepSwitch")
        } else {
            SleepTime.sharedInstance.timer?.invalidate()
            SleepTime.sharedInstance.timer = nil
            SleepSwitch = false
            UserDefaults.standard.setValue(false, forKey: "SleepSwitch")
        }
    }
    

    
    
    func ImageCalleryNavigation(category_id:String,Gallerytitle:String) {
        
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "ImageGalleryViewController") as! ImageGalleryViewController
            vc.SearchTxt = ""
            vc.category_id = category_id
            vc.Gallerytitle = Gallerytitle
            vc.Gallary_Api = IMAGEGALLERY_API
        self.navigationController?.pushViewController(vc, animated: true)
    }

    
    
    
    func Preview(imageData:Data) {
        DispatchQueue.main.async {
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PreviewViewController") as! PreviewViewController
                vc.imageData = imageData
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
    
    
    
}



class SettingsTableCell: UITableViewCell {
    
    @IBOutlet var PayBtn: UIButton!
    @IBOutlet var NotificationSwitch: UISwitch!
    @IBOutlet var SleepTimeSwitch: UISwitch!
    @IBOutlet var SleepTimeLbl: UILabel!
    @IBOutlet var ThemeVu: UIView!
    
//    switchSthle()
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
}

