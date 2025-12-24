//
//  ImageCatagoryViewController.swift
//  Smart Bible
//
//  Created by ajayprasanth on 23/11/23.
//

import UIKit

class ImageCatagoryViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    
    @IBOutlet weak var ImageList:UICollectionView!
    @IBOutlet weak var Banner: UIView!
    @IBOutlet weak var BackIcon: UIImageView!
    @IBOutlet weak var BannerTitle: UILabel!
    
//    @IBOutlet weak var LoaderVu: UIView!
    
    
    var LoaderVu = Music_Player.Loader()
    var category:String = ""
    var TitleTxt:String = ""
    
    var Gallerytitle:[String] = []
    var category_id:[String] = []
    var Gallary_Api:[String] = []
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.BannerTitle.text = TitleTxt
        
        
        let parameters:Dictionary<String, AnyObject> = ["app_id": category as AnyObject,
                                                         "device_type": dev_id_type as AnyObject,
                                                         "package_name": bundleID as AnyObject,
                                                        "app_version": appVersion as AnyObject]

        self.LoaderVu.Load(sourceL: self)
        ImageGalleryViewModel.sharedInstance.ImageFromGallery(urlString: IMAGECATEGORY, params: parameters, completion: {(resultDictionary, error) -> () in

            if resultDictionary != nil {
                
                let data = resultDictionary!["data"] as! Dictionary<String, AnyObject>
                guard let img_list = data["category_list"] as? Array<Dictionary<String, AnyObject>> else {
                    return
                }
                
                // Remove suffix from category names for better display
                // For Quotes: "Honest quotes" -> "Honest", "Fake people quotes" -> "Fake people"
                // For Wallpapers: "Nature wallpapers" -> "Nature" (if applicable)
                if self.TitleTxt == "Quotes" {
                    self.Gallerytitle = img_list.map { (category) -> String in
                        var title = (category["category_name"] as? String) ?? ""
                        // Remove " quotes" or "quotes" from the end
                        title = title.replacingOccurrences(of: " quotes", with: "", options: .caseInsensitive)
                        title = title.replacingOccurrences(of: "quotes", with: "", options: .caseInsensitive)
                        return title.trimmingCharacters(in: .whitespaces)
                    }
                } else if self.TitleTxt == "Wallpapers" {
                    self.Gallerytitle = img_list.map { (category) -> String in
                        var title = (category["category_name"] as? String) ?? ""
                        // Remove " wallpapers" or "wallpapers" from the end
                        title = title.replacingOccurrences(of: " wallpapers", with: "", options: .caseInsensitive)
                        title = title.replacingOccurrences(of: "wallpapers", with: "", options: .caseInsensitive)
                        return title.trimmingCharacters(in: .whitespaces)
                    }
                } else {
                    self.Gallerytitle = img_list.map { ($0["category_name"] as? String)! }
                }
                self.category_id = img_list.map { ($0["category_id"] as? String)! }
                self.Gallary_Api = img_list.map { ($0["cat_thumb_img_url"] as? String)! }
                
                DispatchQueue.main.async {
                    self.ImageList.reloadData()
                    self.LoaderVu.close()
                }
            }
        })
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        let Cellframe = (UIScreen.main.bounds.width-6)/2
        
        let cellSize = CGSize(width:Cellframe-3 , height:Cellframe-3)
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.itemSize = cellSize
        layout.sectionInset = UIEdgeInsets(top: 6, left: 0, bottom: 6, right: 0)
        layout.minimumLineSpacing = 5.0
        layout.minimumInteritemSpacing = 0.0
        self.ImageList.setCollectionViewLayout(layout, animated: true)
        self.ImageList.reloadData()
    }
    

    @IBAction func Back(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    // Add dim gradient overlay to image for better text visibility
    func addDimOverlay(to imageView: UIImageView, textLabel: UILabel) {
        // Remove existing overlay if any
        imageView.subviews.forEach { if $0.tag == 999 { $0.removeFromSuperview() } }
        
        // Create gradient overlay
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = imageView.bounds
        gradientLayer.colors = [
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.6).cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.cornerRadius = 5
        
        // Create container view for gradient
        let overlayView = UIView(frame: imageView.bounds)
        overlayView.tag = 999
        overlayView.layer.insertSublayer(gradientLayer, at: 0)
        overlayView.isUserInteractionEnabled = false
        overlayView.layer.cornerRadius = 5
        overlayView.clipsToBounds = true
        
        imageView.addSubview(overlayView)
        imageView.bringSubviewToFront(textLabel)
        
        // Ensure text label is visible with white color and shadow
        textLabel.textColor = .white
        textLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        textLabel.layer.shadowColor = UIColor.black.cgColor
        textLabel.layer.shadowRadius = 2.0
        textLabel.layer.shadowOpacity = 0.8
        textLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        textLabel.layer.masksToBounds = false
        
        // Update gradient frame when image view bounds change
        DispatchQueue.main.async {
            overlayView.frame = imageView.bounds
            gradientLayer.frame = imageView.bounds
        }
    }
    
    // Update overlay frame after image loads
    func updateOverlayFrame(for imageView: UIImageView) {
        if let overlayView = imageView.subviews.first(where: { $0.tag == 999 }) {
            overlayView.frame = imageView.bounds
            if let gradientLayer = overlayView.layer.sublayers?.first as? CAGradientLayer {
                gradientLayer.frame = imageView.bounds
            }
        }
    }
    
        
    
}



extension ImageCatagoryViewController {
    
    
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
//          return UIEdgeInsets(top: 5, left: 0, bottom: 20, right: 0)
//      }
//
//      func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//
//          return CGSize(width: (self.ImageList.frame.width/2)-5, height: (self.ImageList.frame.width/2)-5)
//      }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.Gallerytitle.count
    }
    
        
        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            
            let cell = self.ImageList.dequeueReusableCell(withReuseIdentifier: "CatagoryCell", for: indexPath) as! CatagoryCell
            
//            cell.ImgHeight.constant = (self.ImageList.frame.width/2)-5
//            cell.ImgWidth.constant = (self.ImageList.frame.width/2)-5
//            
//            cell.TextWidth.constant = (self.ImageList.frame.width/2)-5
//            cell.TextHeight.constant = (self.ImageList.frame.width/2)-5
            
            cell.TitleLbl.text = self.Gallerytitle[indexPath.row]
            cell.layer.cornerRadius = 5
            cell.PexelImage.layer.cornerRadius = 5
            cell.PexelImage.clipsToBounds = true
            
            // Add dim background overlay for text visibility (before image loads)
            self.addDimOverlay(to: cell.PexelImage, textLabel: cell.TitleLbl)
            
            // Load image after overlay is set
            cell.PexelImage.sd_setImage(with: URL(string: Gallary_Api[indexPath.row]), placeholderImage: UIImage(named: "placeholder"), completed: { [weak cell] (image, error, cacheType, url) in
                // Update overlay frame after image loads
                if let cell = cell {
                    self.updateOverlayFrame(for: cell.PexelImage)
                }
            })
            
            return cell
        }
    
        
        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "ImageGalleryViewController") as! ImageGalleryViewController
            vc.category_id = self.category_id[indexPath.row]
            vc.SearchTxt = "Bible%20Quotes"
            vc.Gallerytitle = self.Gallerytitle[indexPath.row]
            vc.Gallary_Api = IMAGEGALLERY_API
            vc.MainTitle = TitleTxt
            self.navigationController?.pushViewController(vc, animated: true)
            
        }
    
    
    
}



