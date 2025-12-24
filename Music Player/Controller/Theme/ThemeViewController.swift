//
//  ThemeViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 28/10/24.
//

import UIKit

class ThemeViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout ,UINavigationControllerDelegate, UIImagePickerControllerDelegate  {

    @IBOutlet weak var themeVu:UIView!
    @IBOutlet weak var themeVuTop:NSLayoutConstraint!
    
    @IBOutlet var ColorList: UICollectionView!
    @IBOutlet var WallpaperList: UICollectionView!
    @IBOutlet var QuotesList: UICollectionView!
    @IBOutlet var DefaultImg: UIImageView!
    
    
    var isDefault:Bool = false
    var wallpaperTitle:[String] = []
    var wallpaperCategory_id:[String] = []
    var wallpaperGallary_Api:[String] = []
    
    var SourceVC:SettingsViewController!
    
    var QuotesTitle:[String] = []
    var QuotesCategory_id:[String] = []
    var QuotesGallary_Api:[String] = []
    
    var SourceImage:UIImage!
    
    let AllcolorS:[String] =  ["ff4000", "ff8000", "ffbf00", "bfff00", "80ff00", "40ff00", "00ff40", "00ff80", "00ffbf", "0080ff", "0040ff", "4000ff", "8000ff", "bf00ff", "ff00bf", "ff0080", "ff0040", "CD5C5C", "F08080", "FA8072", "E9967A", "FFA07A", "DC143C", "FF0000", "B22222", "8B0000", "FFC0CB", "FFB6C1", "FF69B4", "FF1493", "C71585", "DB7093", "FFA07A", "FF7F50", "FF6347", "FF4500", "FF8C00", "FFA500", "FFD700", "FFFF00",  "FFFFE0", "FFFACD", "FAFAD2", "FFEFD5", "FFE4B5", "FFDAB9", "EEE8AA", "F0E68C", "BDB76B", "E6E6FA", "D8BFD8", "DDA0DD", "EE82EE", "DA70D6", "FF00FF", "BA55D3", "9370DB", "663399", "8A2BE2", "9400D3", "9932CC", "8B008B", "800080", "4B0082", "6A5ACD", "483D8B", "7B68EE", "ADFF2F", "7FFF00", "7CFC00", "00FF00", "32CD32", "98FB98", "90EE90", "00FA9A", "00FF7F", "3CB371", "2E8B57", "228B22", "008000", "006400", "9ACD32", "6B8E23", "808000", "556B2F", "66CDAA", "8FBC8B", "20B2AA", "008B8B", "008080", "00FFFF", "E0FFFF", "AFEEEE", "7FFFD4", "40E0D0", "48D1CC", "00CED1", "5F9EA0", "4682B4", "B0C4DE", "B0E0E6", "ADD8E6", "87CEEB", "87CEFA", "00BFFF", "1E90FF", "6495ED", "7B68EE", "4169E1", "0000FF", "0000CD", "00008B", "000080", "191970", "FFF8DC", "FFEBCD", "FFE4C4", "FFDEAD", "F5DEB3", "DEB887", "D2B48C", "BC8F8F", "F4A460", "DAA520", "B8860B", "CD853F", "D2691E", "8B4513", "A0522D", "A52A2A", "800000", "FFFAFA", "F0FFF0", "F5FFFA", "F0FFFF", "F0F8FF", "F8F8FF", "F5F5F5", "FFF5EE", "F5F5DC", "FDF5E6", "FFFAF0", "FFFFF0", "FAEBD7", "FAF0E6", "FFF0F5", "FFE4E1", "DCDCDC", "D3D3D3", "C0C0C0", "A9A9A9", "808080", "696969", "778899", "708090", "2F4F4F"]
    
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.themeVuTop.constant = UIScreen.main.bounds.height/3
        self.themeVu.transform = CGAffineTransform(translationX: 0 , y: UIScreen.main.bounds.height)
        
        
        let ColorcellSize = CGSize(width:38 , height:38)
        self.CollectionSet(cellSize: ColorcellSize, CView: ColorList)
        
        let WallpapercellSize = CGSize(width:80 , height:80)
        self.CollectionSet(cellSize: WallpapercellSize, CView: WallpaperList, spaceleft: 27)
        
        let QuotescellSize = CGSize(width:80 , height:80)
        self.CollectionSet(cellSize: QuotescellSize, CView: QuotesList, spaceleft: 27)
                 
        
        DispatchQueue.main.async {
            self.GetAllimage(category:wallpaper_cat_id, collectionview:self.WallpaperList)
            self.GetAllimage(category:quote_Id, collectionview:self.QuotesList)
        }
        
        self.DefaultStatus()
    }
    
    
    
    func DefaultStatus() {
        if PrimaryColor == UIColor(red: 220.0 / 255.0, green: 56.0 / 255.0, blue: 113.0 / 255.0, alpha: 1.0)  {
            self.DefaultImg.isHidden = false
        } else {
            self.DefaultImg.isHidden = true
        }
        
    }
    
    
    func CollectionSet(cellSize: CGSize, CView:UICollectionView, spaceleft:CGFloat = 0) {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = cellSize
        layout.sectionInset = UIEdgeInsets(top: 0, left: spaceleft, bottom: 0, right: 0)
        layout.minimumLineSpacing = 10
        layout.minimumInteritemSpacing = 10
        CView.setCollectionViewLayout(layout, animated: true)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.themeVu.layer.cornerRadius = 25
        self.themeVu.layer.masksToBounds = true
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        UIView.animate(withDuration: 0.30, animations: {
            self.themeVu.transform = CGAffineTransform(translationX: 0 , y: 0)
            self.view.layoutIfNeeded()
        })
    }

    
    
    @IBAction func Close(_ sender:UIButton) {
        UIView.animate(withDuration: 0.30, animations: {
            self.themeVu.transform = CGAffineTransform(translationX: 0 , y: UIScreen.main.bounds.height)
            self.view.layoutIfNeeded()
        }, completion: {_ in
            self.dismiss(animated: true)
        })
    }
    
    
    
    @IBAction func AllWallpaper_Action(_ sender:UIButton)  {
        
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            self.dismiss(animated: true)
            DispatchQueue.main.async {
                App_Protocol.delegateSetting?.WallpaperNavigate_Action()
            }
        } else {
            DispatchQueue.main.async {
                self.view.makeToast("No internet connection", duration: 2.0, position: .center)
            }
        }
    }

    
    
    @IBAction func AllQuotes_Action(_ sender:UIButton)  {
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            self.dismiss(animated: true)
            DispatchQueue.main.async {
                App_Protocol.delegateSetting?.QuotesNavigate_Action()
            }
        } else {
            DispatchQueue.main.async {
                self.view.makeToast("No internet connection", duration: 2.0, position: .center)
            }
        }
    }
    
    
    @IBAction func setDefault_Action(_ sender:UIButton)  {
        Xib_Support().Alert_Vu_PopupXIBVu(sourceVu: self)
    }
    
    
//    func SetAsDefault() {
//        
//        
//        let alert = UIAlertController(title: "Do you want to save this trimmed audio?", message: nil, preferredStyle: UIAlertController.Style.alert)
//        
//        
//        alert.addAction(UIAlertAction(title: "Cancel", style: UIAlertAction.Style.destructive, handler: {_ in
//            
//        }))
//
//        alert.addAction(UIAlertAction(title: "Apply", style: UIAlertAction.Style.default, handler: {_ in
//        
//        }))
//
//        
//        self.present(alert, animated: true, completion: nil)
//        
//         
//    }
    
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}

extension ThemeViewController {

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
            switch collectionView {
            case ColorList:
                return AllcolorS.count
            case WallpaperList:
                return self.wallpaperTitle.count
            case QuotesList:
                return self.QuotesTitle.count
            default:
                return 0
            }
        }
        
        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            
            switch collectionView {
            case ColorList:
                
                let Cell = (self.ColorList.dequeueReusableCell(withReuseIdentifier: "ColorCollectionViewCell", for: indexPath) as! ColorCollectionViewCell)
                
                    Cell.backgroundColor = HexColorConvert().hexStringToUIColor(hex: AllcolorS[indexPath.row])
                
                        if HexColorConvert().hexStringToUIColor(hex: AllcolorS[indexPath.row]) == PrimaryColor {
                            Cell.TickImg.isHidden = false
                        } else {
                            Cell.TickImg.isHidden = true
                        }
                    
                    Cell.layer.cornerRadius = 5
                
                return Cell
                
            case WallpaperList:
                
                let Cell = (self.WallpaperList.dequeueReusableCell(withReuseIdentifier: "WallpaperCollectionViewCell", for: indexPath) as! WallpaperCollectionViewCell)
                
                    Cell.WallpaperTxt.text = self.wallpaperTitle[indexPath.row]
                    Cell.layer.cornerRadius = 5
                    Cell.WallpaperImg.layer.cornerRadius = 5
                    Cell.WallpaperImg.clipsToBounds = true
                    
                    // Add dim background overlay for text visibility (before image loads)
                    self.addDimOverlay(to: Cell.WallpaperImg, textLabel: Cell.WallpaperTxt)
                    
                    // Load image after overlay is set
                    Cell.WallpaperImg.sd_setImage(with: URL(string: wallpaperGallary_Api[indexPath.row]), placeholderImage: UIImage(named: "placeholder"), completed: { [weak Cell] (image, error, cacheType, url) in
                        // Update overlay frame after image loads
                        if let cell = Cell {
                            self.updateOverlayFrame(for: cell.WallpaperImg)
                        }
                    })
                
                return Cell
                
            case QuotesList:
                
                let Cell = (self.QuotesList.dequeueReusableCell(withReuseIdentifier: "QuotesCollectionViewCell", for: indexPath) as! QuotesCollectionViewCell)
                
                    Cell.Quotestxt.text = self.QuotesTitle[indexPath.row]
                    Cell.layer.cornerRadius = 5
                    Cell.QuotesImg.layer.cornerRadius = 5
                    Cell.QuotesImg.clipsToBounds = true
                    
                    // Add dim background overlay for text visibility (before image loads)
                    self.addDimOverlay(to: Cell.QuotesImg, textLabel: Cell.Quotestxt)
                    
                    // Load image after overlay is set
                    Cell.QuotesImg.sd_setImage(with: URL(string: QuotesGallary_Api[indexPath.row]), placeholderImage: UIImage(named: "placeholder"), completed: { [weak Cell] (image, error, cacheType, url) in
                        // Update overlay frame after image loads
                        if let cell = Cell {
                            self.updateOverlayFrame(for: cell.QuotesImg)
                        }
                    })
                
                return Cell
                
            default:
                let Cell = (self.ColorList.dequeueReusableCell(withReuseIdentifier: "ColorCollectionViewCell", for: indexPath) as! ColorCollectionViewCell)
                return Cell
            }

        }
    
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        
        switch collectionView {
            
        case self.ColorList:
                        
                UserDefaults.standard.set(HexColorConvert().hexStringToUIColor(hex: self.AllcolorS[indexPath.row]), forKey: "PrimaryColor")
                PrimaryColor = UserDefaults.standard.color(forKey: "PrimaryColor")!
                self.DefaultStatus()
                self.ColorList.reloadData()
                App_Protocol.delegateSetting?.setColor()
                App_Protocol.delegatePlayer?.ColorReload()
            
            
        case self.WallpaperList:
            
            if indexPath.row == 0 {
                self.getImage()
            } else {
                self.dismiss(animated: true)
                DispatchQueue.main.async {
                    App_Protocol.delegateSetting?.ImageCalleryNavigation(category_id: self.wallpaperCategory_id[indexPath.row], Gallerytitle: self.wallpaperTitle[indexPath.row])
                }
            }
        case self.QuotesList:
            if indexPath.row == 0 {
                self.getImage()
            } else {
                self.dismiss(animated: true)
                DispatchQueue.main.async {
                    App_Protocol.delegateSetting?.ImageCalleryNavigation(category_id: self.QuotesCategory_id[indexPath.row], Gallerytitle: self.QuotesTitle[indexPath.row])
                }
            }
            
        default:
            break
        }
        
        
    }
    
        
    
}


extension  ThemeViewController {
    
    
    func getImage() {
        let imagePickerController = UIImagePickerController()
            imagePickerController.allowsEditing = false //If you want edit option set "true"
            imagePickerController.sourceType = .photoLibrary
            imagePickerController.delegate = self
        self.present(imagePickerController, animated: true, completion: nil)
    }
    
    
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        let tempImage = info[UIImagePickerController.InfoKey.originalImage] as! UIImage
        self.SourceImage  = tempImage
        App_Protocol.delegateSetting?.Preview(imageData: self.SourceImage.pngData()!)
        self.dismiss(animated: true, completion: nil)
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true, completion: nil)
    }

}


extension ThemeViewController {
     
    func GetAllimage(category:String, collectionview:UICollectionView) {
        let parameters:Dictionary<String, AnyObject> = ["app_id": category as AnyObject,
                                                         "device_type": dev_id_type as AnyObject,
                                                         "package_name": bundleID as AnyObject,
                                                        "app_version": appVersion as AnyObject]

        ImageGalleryViewModel.sharedInstance.ImageFromGallery(urlString: IMAGECATEGORY, params: parameters, completion: {(resultDictionary, error) -> () in

            if resultDictionary != nil {
                
                let data = resultDictionary!["data"] as! Dictionary<String, AnyObject>
                guard let img_list = data["category_list"] as? Array<Dictionary<String, AnyObject>> else {
                    return
                }
                
                
                switch collectionview {
                case self.WallpaperList:
                    
                    self.wallpaperTitle.append("")
                    self.wallpaperCategory_id.append("")
                    self.wallpaperGallary_Api.append("")
                    
                    self.wallpaperTitle.append(contentsOf: img_list.map { ($0["category_name"] as? String)! })
                    self.wallpaperCategory_id.append(contentsOf: img_list.map { ($0["category_id"] as? String)! })
                    self.wallpaperGallary_Api.append(contentsOf: img_list.map { ($0["cat_thumb_img_url"] as? String)! })
                    
                case self.QuotesList:
                    self.QuotesTitle.append("")
                    self.QuotesCategory_id.append("")
                    self.QuotesGallary_Api.append("")
                    
                    // Remove "quotes" or " quotes" suffix from category names
                    // e.g., "Honest quotes" -> "Honest", "Fake people quotes" -> "Fake people"
                    let cleanedTitles = img_list.map { (category) -> String in
                        var title = (category["category_name"] as? String) ?? ""
                        // Remove " quotes" or "quotes" from the end
                        title = title.replacingOccurrences(of: " quotes", with: "", options: .caseInsensitive)
                        title = title.replacingOccurrences(of: "quotes", with: "", options: .caseInsensitive)
                        return title.trimmingCharacters(in: .whitespaces)
                    }
                    
                    self.QuotesTitle.append(contentsOf: cleanedTitles)
                    self.QuotesCategory_id.append(contentsOf: img_list.map { ($0["category_id"] as? String)! })
                    self.QuotesGallary_Api.append(contentsOf: img_list.map { ($0["cat_thumb_img_url"] as? String)! })
                    
                     
                default:
                    break
                }
                
                
                
                DispatchQueue.main.async {
                        collectionview.reloadData()
    //                    self.LoaderVu.close()
                }
            }
        })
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
        textLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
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
