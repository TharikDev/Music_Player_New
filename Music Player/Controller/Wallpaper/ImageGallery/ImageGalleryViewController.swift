//
//  ImageGalleryViewController.swift
//  Smart Bible
//
//  Created by ajayprasanth on 22/07/23.
//

import UIKit
import SDWebImage


class ImageGalleryViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    var SmallIconApi:[String] = []
    var originalApi:[String] = []
    var mediumApi:[String] = []
    
    @IBOutlet weak var Banner: UIView!
    @IBOutlet weak var BackIcon: UIImageView!
    @IBOutlet weak var BannerTitle: UILabel!
    
    @IBOutlet weak var ImageList:UICollectionView!
//    @IBOutlet weak var LoaderVu: UIView!
    
    var ADView: UIView!
    
    var SearchTxt:String = "jesus"
    var Gallerytitle:String = ""
    var category_id:String = ""
    var Gallary_Api:String = ""
    var ImageApi:[String] = []
    
    var MainTitle:String = ""
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        

        
        let parameters:Dictionary<String, AnyObject> = ["category_id": category_id as AnyObject,
                                                         "device_type": dev_id_type as AnyObject,
                                                         "package_name": bundleID as AnyObject,
                                                         "app_version": appVersion as AnyObject,
                                                         "page_limit": "0" as AnyObject]


        ImageGalleryViewModel.sharedInstance.ImageFromGallery(urlString: Gallary_Api, params: parameters, completion: {(resultDictionary, error) -> () in

            if resultDictionary != nil {

                let data = resultDictionary!["data"] as! Dictionary<String, AnyObject>
                let img_list = data["img_list"]! as! Array<Dictionary<String, AnyObject>>

                self.SmallIconApi = img_list.map { ($0["image_url"] as? String)! }
                self.originalApi = img_list.map { ($0["image_url"] as? String)! }
                self.mediumApi = img_list.map { ($0["image_url"] as? String)! }

                DispatchQueue.main.async {
                    if PaymentHistory.sharedInstance.paymentInfoVerify() {
                        for i in 0 ..< self.mediumApi.count {
                            if (i != 0) && (i % show_native_ads_row == 0) {
                                self.ImageApi.append("ADS")
                             }
                            self.ImageApi.append(self.mediumApi[i])
                        }
                    } else {
                        self.ImageApi = self.mediumApi
                    }
                    self.ImageList.reloadData()
//                    self.LoaderVu.isHidden = true
                }
            }

        })
        
        
        
        
        self.BannerTitle.text = Gallerytitle
    }
    

    

    
    override func viewDidAppear(_ animated: Bool) {
        self.ADView =  UIView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width-10, height: (self.ImageList.frame.width/1.2)-6))
        Xib_Support().TestAdView_PopupXIBVu(MainVu: self.ADView, SourceVc: self)
    }
    
    
    @IBAction func Back(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    
}




extension ImageGalleryViewController {
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        
          return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
      }

      func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {

          if self.ImageApi[indexPath.row] == "ADS" {
              return CGSize(width: (self.ImageList.frame.width), height: (self.ImageList.frame.width/1.2)-3)
          } else {
              return CGSize(width: (self.ImageList.frame.width/2), height: (self.ImageList.frame.width/1.2)-3)
          }
                    
      }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.ImageApi.count
    }
    
        
        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            
            let cell = self.ImageList.dequeueReusableCell(withReuseIdentifier: "ImageCell", for: indexPath) as! ImageCell
            
            if self.ImageApi[indexPath.row] == "ADS" {
                cell.PexelImage.isHidden = true
                cell.ADViewHeight.constant = (self.ImageList.frame.width/1.2)
                cell.ADViewWidth.constant = UIScreen.main.bounds.width-12 //(self.ImageList.frame.width)-6
                cell.ADView.layer.masksToBounds = true
                cell.ADView.isHidden = false
                cell.ADView.addSubview(ADView)
            } else {
                cell.ADView.isHidden = true
                cell.PexelImage.isHidden = false
                cell.ImgHeight.constant = (self.ImageList.frame.width/1.2)
                cell.ImgWidth.constant = (self.ImageList.frame.width/2)-6
                
                cell.PexelImage.sd_setImage(with: URL(string: ImageApi[indexPath.row]), placeholderImage: UIImage(named: "placeholder"))
            }
            
            
            return cell
        }
    
        
        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            if self.ImageApi[indexPath.row] != "ADS" {
                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "CreateImageViewController") as! CreateImageViewController
                vc.originalApi = self.ImageApi
                vc.mediumApi = self.ImageApi
                vc.ImageIndex = indexPath.row
                vc.PageTitle = Gallerytitle
                vc.MainTitle = MainTitle
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
    
}



extension UITableView {
    func scrollToBottom(animated: Bool = true) {
        let section = self.numberOfSections
        if section > 0 {
            let row = self.numberOfRows(inSection: section - 1)
            if row > 0 {

                self.scrollToRow(at: IndexPath(row: row-1, section: section-1), at: .bottom, animated: animated)
            }
        }
    }
}

