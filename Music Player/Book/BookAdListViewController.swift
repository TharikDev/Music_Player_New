//
//  BookAdListViewController.swift
//  NKJV Bible
//
//  Created by ajayprasanth on 31/05/24.
//

import UIKit

class BookAdListViewController: UIViewController {
    @IBOutlet var BookCatagory : UICollectionView!
//    @IBOutlet weak var BannerConstrain: NSLayoutConstraint!
//    @IBOutlet weak var BannerVu: UIView!
    
    var BookDictionary: Array<Dictionary<String, AnyObject>> = []
    var book_cat_id: String = "0"
    var AllMoreLink: [String] = []
    
    var bookThumbURL: [String] = []
    var book_age: [String] = []
    var book_id: [String] = []
    var book_name: [String] = []
    var book_published_by: [String] = []
    var book_url: [String] = []
    var storeTitle: [String] = []
    
    var ImgWidth: CGFloat = 0.0
    var ImgHeight: CGFloat = 0.0
    let Themecolor = UserDefaults.standard.color(forKey: "AppThemeColor") ?? PrimaryColor
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        

        self.BookCatagory!.register(UINib(nibName: "BookCell", bundle: nil), forCellWithReuseIdentifier: "BookCell")
        
        
        if (UIDevice.current.userInterfaceIdiom == UIUserInterfaceIdiom.pad) {
            self.ImgWidth = (ScreenWidth/3)-24
            self.ImgHeight = (ScreenWidth/2)
        } else {
            self.ImgWidth = (ScreenWidth/2)-24
            self.ImgHeight = (ScreenWidth/1.4)
        }
        
        
        let cellSize:CGSize = CGSize(width:self.ImgWidth , height:self.ImgHeight)
        
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.itemSize = cellSize
        layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        layout.minimumLineSpacing = 0.0
        layout.minimumInteritemSpacing = 0.0
        self.BookCatagory.setCollectionViewLayout(layout, animated: true)

        
        self.ApiCall(Apiid: book_cat_id)
    }
    
    
    
    
    func ApiCall(Apiid:String) {
        let parameters:Dictionary<String, AnyObject> = ["book_cat_id": Apiid as AnyObject]
        
        self.AllMoreLink = CoreDataModel.sharedInstance.GetMoreBookShare(entity: CDMoreBookApi)
         
        
        self.bookThumbURL.removeAll()
        self.book_age.removeAll()
        self.book_id.removeAll()
        self.book_name.removeAll()
        self.book_published_by.removeAll()
        self.book_url.removeAll()
        self.storeTitle.removeAll()
        

        for item in self.AllMoreLink {
            let itemSeperate = item.components(separatedBy: "####")
            self.bookThumbURL.append(itemSeperate[0])
            self.book_age.append(itemSeperate[1])
            self.book_id.append(itemSeperate[2])
            self.book_name.append(itemSeperate[3])
            self.book_published_by.append(itemSeperate[4])
            self.book_url.append(itemSeperate[5])
            self.storeTitle.append(itemSeperate[6])
            
        }
        
    }
    
    
    
    @IBAction func Back(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}


extension BookAdListViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    


       func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
           return self.AllMoreLink.count
       }
       

     
       func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

           
        let cell = self.BookCatagory!.dequeueReusableCell(withReuseIdentifier: "BookCell", for: indexPath) as! BookCell
//            cell.BookCatagoryList.text = self.book_name[indexPath.item]
           
           
           if let CoverImage = ImageLoader.getImageFromDir(imageName: self.bookThumbURL[indexPath.item], FolderName: "BookImageS") {
               cell.BookImage.image = CoverImage.imageWithSize(scaledToSize: CGSize(width: self.ImgWidth, height: self.ImgHeight))
           } else {
               cell.BookImage.image = UIImage(named: "bookplaceholder")!.imageWithSize(scaledToSize: CGSize(width: self.ImgWidth, height: self.ImgHeight))
           }
           
           
           cell.BookLinkBtn.tag = indexPath.item
           cell.BookLinkBtn.addTarget(self, action: #selector(ClickBookLink), for: .touchUpInside)
           cell.BookLinkBtn.layer.cornerRadius = 5
           cell.BookImgLinkBtn.tag = indexPath.item
           cell.BookImgLinkBtn.addTarget(self, action: #selector(ClickBookLink), for: .touchUpInside)
           
           
    
         return cell
       }
    

   func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
       
   }
    
    
    
    
    @objc func ClickBookLink(sender: UIButton!) {
        UIApplication.shared.open(URL(string: self.book_url[sender.tag])!)
    }
    
    
}
