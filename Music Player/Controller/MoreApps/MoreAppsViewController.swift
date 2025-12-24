//
//  MoreAppsViewController.swift
//  NKJV Bible
//
//  Created by ajayprasanth on 04/06/24.
//

import UIKit

class MoreAppsViewController: UIViewController {
    
    @IBOutlet var MoreAppList : UICollectionView!
    @IBOutlet weak var BannerConstrain: NSLayoutConstraint!
    @IBOutlet weak var BannerVu: UIView!
    
    
    var BookDictionary: Array<Dictionary<String, AnyObject>> = []
    var book_cat_id: String = "0"
    var AllMoreLink: [String] = []
    
    
    var appId: [String] = []
    var appName: [String] = []
    var thumburl: [String] = []
    var appurl: [String] = []
    var developed_by: [String] = []
    var apptype: [String] = []
    let Themecolor = UserDefaults.standard.color(forKey: "AppThemeColor") ?? PrimaryColor

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.MoreAppList!.register(UINib(nibName: "MoreCell", bundle: nil), forCellWithReuseIdentifier: "MoreCell")
        
        let cellSize = CGSize(width:(ScreenWidth/3)-12 , height:(ScreenWidth/3)+54)
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.itemSize = cellSize
        layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 6, right: 0)
        layout.minimumLineSpacing = 0.0
        layout.minimumInteritemSpacing = 0.0
        self.MoreAppList.setCollectionViewLayout(layout, animated: true)

        
        self.ApiCall(Apiid: book_cat_id)
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        DispatchQueue.main.async {
            self.MoreAppList.reloadData()
        }
    }
    
    
    @IBAction func Back(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }

    
    
    func ApiCall(Apiid:String) {
        
        self.AllMoreLink = CoreDataModel.sharedInstance.GetAppImageSave(entity: CDMoreAppApi)
        
        self.appId.removeAll()
        self.appName.removeAll()
        self.apptype.removeAll()
        self.appurl.removeAll()
        self.developed_by.removeAll()
        self.thumburl.removeAll()
            

        for item in self.AllMoreLink {
            let itemSeperate = item.components(separatedBy: "####")
            
            self.appId.append(itemSeperate[0])
            self.appName.append(itemSeperate[1])
            self.apptype.append(itemSeperate[2])
            self.appurl.append(itemSeperate[3])
            self.developed_by.append(itemSeperate[4])
            self.thumburl.append(itemSeperate[5])
            
        }
        
        
        self.MoreAppList.reloadData()
    }
    
    

}

extension MoreAppsViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    
       func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
           return self.appName.count
       }
       
       func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
           
        let cell = self.MoreAppList!.dequeueReusableCell(withReuseIdentifier: "MoreCell", for: indexPath) as! MoreCell

           
           if let CoverImage = ImageLoader.getImageFromDir(imageName: self.thumburl[indexPath.item], FolderName: "AppimageS") {
               cell.MoreImage.image = CoverImage.imageWithSize(scaledToSize: CGSize(width: ScreenWidth/3, height: ScreenWidth/3))
           } else {
               cell.MoreImage.image = UIImage(named: "appPlaceholder")
           }
           
           if var click = UserDefaults.standard.array(forKey: "Clicked_Link")  as? [String] {
               cell.NewTag.isHidden = click.contains(self.appName[indexPath.item])
           }
           
           cell.MoreImage.layer.cornerRadius = 20
           cell.MoreLinktxt.text = self.appName[indexPath.item]
           
           cell.MoreLinkBtn.tag = indexPath.item
           cell.MoreLinkBtn.addTarget(self, action: #selector(ClickBookLink), for: .touchUpInside)
           
           
         return cell
       }
    

    
//   func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//       
//   }
    
    
    
    
    @objc func ClickBookLink(sender: UIButton!) {
        
        UIApplication.shared.open(URL(string: self.appurl[sender.tag])!)
        
        if UserDefaults.standard.array(forKey: "Clicked_Link") == nil {
            UserDefaults.standard.setValue([self.appName[sender.tag]], forKey: "Clicked_Link")
        } else {
            if var click:[String] = UserDefaults.standard.array(forKey: "Clicked_Link")  as? [String] {
                if !click.contains(self.appName[sender.tag]) {
                    click.append(self.appName[sender.tag])
                    UserDefaults.standard.setValue(click, forKey: "Clicked_Link")
                }
            }
        } 
    }
    
    
    
    
    
}
