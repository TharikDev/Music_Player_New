//
//  MenuVu.swift
//  Music Player
//
//  Created by ajayprasanth on 26/09/24.
//

import UIKit
import MediaPlayer

class MenuVu: UIView, AppMenuProtocol {
    var MainView:UIViewController!
    @IBOutlet weak var MenuTable_BottomConstrain: NSLayoutConstraint!
    @IBOutlet weak var MenuTable_HeighrConstrain: NSLayoutConstraint!
    
    @IBOutlet weak var WallpaperBG_lbl: UILabel!
    @IBOutlet weak var QuotesBG_lbl: UILabel!
    @IBOutlet weak var PlaylistBG_lbl: UILabel!
    @IBOutlet weak var MoreAppBG_lbl: UILabel!
    @IBOutlet weak var BookBG_lbl: UILabel!
    @IBOutlet weak var AppCount: UILabel!
    
    @IBOutlet weak var Appimg: UIImageView!
    @IBOutlet weak var AppTxt: UILabel!
    @IBOutlet weak var AdTxt: UILabel!
    @IBOutlet weak var BoolVu: UIView!
    @IBOutlet weak var BGblur: UIVisualEffectView!
    
    
    
    
    var SelectedApp: String = ""
    var AppLinks: String = ""
    
    let status = MPMediaLibrary.authorizationStatus()
    
    override func draw(_ rect: CGRect) {
        self.MenuTable_BottomConstrain.constant = -ScreenWidth
        
        self.WallpaperBG_lbl.layer.cornerRadius = 8
        self.QuotesBG_lbl.layer.cornerRadius = 8
        self.PlaylistBG_lbl.layer.cornerRadius = 8
        self.MoreAppBG_lbl.layer.cornerRadius = 8
        self.BookBG_lbl.layer.cornerRadius = 8

        
        self.WallpaperBG_lbl.layer.masksToBounds = true
        self.QuotesBG_lbl.layer.masksToBounds = true
        self.PlaylistBG_lbl.layer.masksToBounds = true
        self.MoreAppBG_lbl.layer.masksToBounds = true
        self.BookBG_lbl.layer.masksToBounds = true
        
        
        self.openAnimation()
        
        App_Protocol.delegateAppMenu = self
        self.RefreshApp()
        
        let books = CoreDataModel.sharedInstance.GetMoreBookShare(entity: CDMoreBookApi)
        
        if books.count > 0 {
            self.BoolVu.alpha = 1.0
            self.MenuTable_HeighrConstrain.constant = 300
        } else {
            self.BoolVu.alpha = 0.0
            self.MenuTable_HeighrConstrain.constant = 200
        }
        
        
    }
    
    
    
    func RefreshApp() {
        UIView.animate(withDuration: 0.2, animations: {
            self.Appimg.transform = CGAffineTransform(scaleX: 0.0, y: 0.0)
            self.AdTxt.alpha = 0.0
            self.AppTxt.alpha = 0.0
        }, completion: {_ in 
            
            let allAppdata = CoreDataModel.sharedInstance.GetAppImageSave(entity: CDMoreAppApi)
            
            print("allAppdata :",allAppdata.count)
            print("Clicked_Link :", (UserDefaults.standard.array(forKey: "Clicked_Link")?.count ?? 0))
            print("new link :",((UserDefaults.standard.array(forKey: "Clicked_Link")?.count ?? 0)-1))
            
            let NotOpenApp = allAppdata.count-((UserDefaults.standard.array(forKey: "Clicked_Link")?.count ?? 0))
            
            self.AppCount.isHidden = (NotOpenApp <= 0)
            self.AppCount.text = "\(NotOpenApp)"
            self.AppCount.RoundLbl()
            
            if !allAppdata.isEmpty {
                let randowNumber = Int.random(in: 0..<allAppdata.count)
                self.SelectedApp = allAppdata[randowNumber]
                
                let itemSeperate = self.SelectedApp.components(separatedBy: "####")
                self.AppTxt.text = itemSeperate[1]
                
                if let CoverImage = ImageLoader.getImageFromDir(imageName: itemSeperate[5], FolderName: "AppimageS") {
                    self.Appimg.image =  CoverImage.imageWithSize(scaledToSize: CGSize(width: ScreenWidth/3, height: ScreenWidth/3))
                } else {
                    self.Appimg.image = UIImage(named: "appPlaceholder")
                }
                self.AppAnimation()
                
                self.AppLinks = itemSeperate[3]
            }
        })
    }
    
    
    

    
    func openAnimation() {
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.2) {
            UIView.animate(withDuration: 0.6, animations: {
                self.BGblur.alpha = 1
                self.MenuTable_BottomConstrain.constant = 0
                self.layoutIfNeeded()
            })
        }
    }
    
    
    
    
    
    func AppAnimation() {
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1.4) {
            UIView.animate(withDuration: 0.4, animations: {
                self.Appimg.transform = CGAffineTransform(scaleX: 0.7, y: 0.7)
            },completion: { _ in
                UIView.animate(withDuration: 0.2, animations: {
                    self.Appimg.transform = CGAffineTransform(scaleX: 0.4, y: 0.4)
                },completion: { _ in
                    UIView.animate(withDuration: 0.4, animations: {
                        self.Appimg.transform = CGAffineTransform.identity
                    },completion: { _ in
                        UIView.animate(withDuration: 0.4, animations: {
                            self.AdTxt.alpha = 1.0
                            self.AppTxt.alpha = 1.0
                        })
                    })
                })
            })
        }
    }
    
     
    
    
    
    
    
    
    func close_Menu() {
        UIView.animate(withDuration: 0.6, animations: {
            self.MenuTable_BottomConstrain.constant = -ScreenWidth
            self.BGblur.alpha = 0
            self.layoutIfNeeded()
        },completion: { _ in
            self.removeFromSuperview()
        })
    }
    
    
    @IBAction func Close_Action(_ sender: Any) {
        self.close_Menu()
    }
    
    @IBAction func Menulist_Action(_ sender: UIButton) {
        switch  sender.tag {
            
        case 0:
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "ImageCatagoryViewController") as! ImageCatagoryViewController
                    vc.category = wallpaper_cat_id
                    vc.TitleTxt = "Wallpapers"
                self.MainView.navigationController?.pushViewController(vc, animated: true)
            } else {
                self.makeToast("No internet connection", duration: 2.0, position: .bottom)
            }
        case 1:
            
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "ImageCatagoryViewController") as! ImageCatagoryViewController
                    vc.category = quote_Id
                    vc.TitleTxt = "Quotes"
                self.MainView.navigationController?.pushViewController(vc, animated: true)
            } else {
                self.makeToast("No internet connection", duration: 2.0, position: .bottom)
            }
        case 2:
           
            if self.status.rawValue == 0 {
                App_Protocol.delegateHomeFuncs?.PermissionCall()
            } else {
                App_Protocol.delegatePlayer?.minimisePlayer()
                    let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "SongselectVC") as! SongselectVC
                    self.MainView.navigationController?.pushViewController(vc, animated: true)
            }
            
            
        case 3:
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                if CoreDataModel.sharedInstance.GetAppImageSave(entity: CDMoreAppApi).count > 0 {
                    let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "MoreAppsViewController") as! MoreAppsViewController
                    self.MainView.navigationController?.pushViewController(vc, animated: true)
                } else {
                    UIApplication.shared.open(URL(string: moreLink)!)
                }
            } else {
                DispatchQueue.main.async {
                    self.MainView.view.makeToast("No internet connection", duration: 2.0, position: .center)
                }
            }
        case 4:
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "BookAdListViewController") as! BookAdListViewController
                self.MainView.navigationController?.pushViewController(vc, animated: true)
            } else {
                DispatchQueue.main.async {
                    self.MainView.view.makeToast("No internet connection", duration: 2.0, position: .center)
                }
            }
            
        case 5:
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                UIApplication.shared.open(URL(string: AppLinks)!)
            } else {
                DispatchQueue.main.async {
                    self.MainView.view.makeToast("No internet connection", duration: 2.0, position: .center)
                }
            }
            break
            
        default:
            break
        }
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.2) {
            self.close_Menu()
        }
    }
    
    
    
}
