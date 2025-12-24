//
//  CreateImageViewController.swift
//  Smart Bible
//
//  Created by ajayprasanth on 02/09/23.
//

import UIKit
import Photos

class CreateImageViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    
    @IBOutlet weak var ImageCellView: UICollectionView!
//    @IBOutlet weak var Loader: UIView!
    @IBOutlet weak var SlideTitle: UILabel!
//    @IBOutlet weak var AdBannerView: UIView!
    
    
    var LoaderVu = Loader()


    
    var originalApi:[String] = []
    var mediumApi:[String] = []
    var ImageApi:[String] = []
    var FolderImageApi:[URL] = []
    
    var imageRectsize: CGRect = CGRect(x: 0, y: 0, width: 0, height: 200)
    
    var ADView: UIView!
     
    
    
    
    var Img:String = ""
    var ImgVerse:[String] = []
    var ImgVerseTitle:[String] = []
    var saveImage:UIImage?
    var ImgPosition:[Int] = []
    var ShareImg:[URL] = []
    
    var Imgcount = 0
    var SelectedPath: Int = 0
    var ImgHeight = ScreenHeight-(160+StatusbarHeight)
    var ImageCell:ImageCollectionViewCell?
    var fileURL: URL!
    var ImageIndex: Int = 0
    
    var FolderImage: Bool = false
    var PageTitle: String = "Image"
    var MainTitle:String = ""

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
//        for _ in 0 ..< ImgVerseTitle.count {
//            ImgPosition.append(Int.random(in: 1..<10))
//        }
         
        
//        if PaymentHistory.sharedInstance.paymentInfoVerify() {
//            for i in 0 ..< mediumApi.count {
//                if (i != 0) && (i % 8 == 0) {
//                    self.ImageApi.append("ADS")
//                 }
//                self.ImageApi.append(self.mediumApi[i])
//            }
//        } else {
            self.ImageApi = self.mediumApi
//        }
                        
         
        
        
        self.SlideTitle.text = self.PageTitle
        self.SelectedPath = ImageIndex
        
        let indexPath = IndexPath(row: ImageIndex, section: 0)
        
        DispatchQueue.main.async {
            self.ImageCellView.isPagingEnabled = false
            self.ImageCellView.scrollToItem(at: indexPath, at: UICollectionView.ScrollPosition.centeredHorizontally, animated: false)
            self.ImageCellView.isPagingEnabled = true
          }
    
    
        
    }
    
    override func viewDidLayoutSubviews() {
        let cellSize = CGSize(width:ScreenWidth , height:self.view.frame.height-(StatusbarHeight+60))
        self.initCollectionVu(cellSize: cellSize)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        let cellSize = CGSize(width:ScreenWidth , height:self.view.frame.height-(StatusbarHeight+60))
        self.initCollectionVu(cellSize: cellSize)
    }
    
    
    func initCollectionVu(cellSize: CGSize) {
        let layout = UICollectionViewFlowLayout()
            layout.scrollDirection = .horizontal
            layout.itemSize = cellSize
            layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
            layout.minimumLineSpacing = 0.0
            layout.minimumInteritemSpacing = 0.0
        self.ImageCellView.setCollectionViewLayout(layout, animated: true)
        
        DispatchQueue.main.async {
            self.ADView = UIView(frame: CGRect(x: 0, y: 8, width: ScreenWidth, height: self.view.frame.height-(StatusbarHeight+60)))
            self.ADView.backgroundColor = UIColor.clear
            Xib_Support().TestAdView_PopupXIBVu(MainVu: self.ADView, SourceVc: self)
            self.ImageCellView.reloadData()
        }
    }
    
    
    @IBAction func Back(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func Save(_ sender: Any) {
        DispatchQueue.main.async {
            self.LoaderVu.close()
            self.LoaderVu.Load(sourceL: self, lodertxt: "Downloading...")
            ImageLoader.image(for: URL(string: self.originalApi[self.SelectedPath])!) { image in
                if let imagesource:UIImage = image {
                    imagesource.photoPermission(SourceVc: self)
                    UserDefaults.standard.setValue(UserDefaults.standard.integer(forKey: "CallAd")+1, forKey: "CallAd")
                    if UserDefaults.standard.integer(forKey: "CallAd") >= 10 {
                        loaderProgress.shared.callVu(SourceVu: (UIApplication.shared.keyWindow?.rootViewController)!,adtype: "Reward_Interstitial_AD")
                        UserDefaults.standard.setValue(0, forKey: "CallAd")
                    }
                    self.LoaderVu.close()
                } else {
                    DispatchQueue.main.async {
                        self.view.makeToast("Image not saved in gallery", duration: 2.0, position: .center)
                    }
                    self.LoaderVu.close()
                }
            }
        }
    }
     
    
    
    func getData(from url: URL, completion: @escaping (Data?, URLResponse?, Error?) -> ()) {
        URLSession.shared.dataTask(with: url, completionHandler: completion).resume()
    }
    
    
    
    @IBAction func Like_Action(_ sender: Any) {
        
    }
    
        
    @IBAction func SetWallpaper_Action(_ sender: Any) {
                          
        if let url = URL(string: self.originalApi[self.SelectedPath]) {
        URLSession.shared.dataTask(with: url) { (data, response, error) in
          guard let imageData = data else { return }
            DispatchQueue.main.async {
                let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PreviewViewController") as! PreviewViewController
                    vc.imageurl = self.originalApi[self.SelectedPath]
                    vc.imageData = imageData
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }.resume()
      }
        
                
        
        
//        UIImage(contentsOfFile: self.originalApi[self.SelectedPath])!.saveToDocuments(filename:"BG.png")
        
//        if let Image:UIImage = UIImage(contentsOfFile: self.originalApi[self.SelectedPath]) {
//            Image.saveToDocuments(filename:"BG.png")
//        } else {
//            (UIApplication.shared.keyWindow?.rootViewController)!.view.makeToast("Try Next time", duration: 2.0, position: .bottom)
//        }

    }
    
    
    

    func DeleteImg() {
         let fileManager = FileManager.default
        
        if self.SelectedPath >= FolderImageApi.count {
            self.SelectedPath = FolderImageApi.count-1
        }
        
         let myDocuments = FolderImageApi[self.SelectedPath]
        
            do {
                try fileManager.removeItem(at: myDocuments)
            } catch {
                return
            }
        
        self.originalApi.remove(at: self.SelectedPath)
        self.mediumApi.remove(at: self.SelectedPath)
        self.FolderImageApi.remove(at: self.SelectedPath)

        self.ImageCellView.reloadData()
        
        if self.FolderImageApi.isEmpty {
            self.navigationController?.popViewController(animated: true)
        }
        
    }
    
    
    

    @IBAction func Share(_ sender: Any) {
        
        let Path = self.originalApi[self.SelectedPath].components(separatedBy: "/")
        self.LoaderVu.Load(sourceL: self)
        DispatchQueue.main.async {
            let url = URL(fileURLWithPath: NSTemporaryDirectory())
            self.fileURL = url.appendingPathComponent(Path[Path.count-1])
            if self.FolderImage {
                try! UIImage(contentsOfFile: self.originalApi[self.SelectedPath])!.pngData()?.write(to: self.fileURL)
                self.sharedImage(sharedUrl: [self.fileURL])
                self.LoaderVu.close()
            } else {
                ImageLoader.image(for: URL(string: self.originalApi[self.SelectedPath])!) { image in
                    if let sourceImg = image {
                        try! image!.pngData()?.write(to: self.fileURL)
                        self.sharedImage(sharedUrl: [self.fileURL])
                        self.LoaderVu.close()
                    } else {
                        self.LoaderVu.close()
                        self.view.makeToast("Try later", duration: 2.0, position: .center)
                    }
                }
            }
        }
    }
    
    
    
    
    
    func ImageCreate() {
        if Imgcount < ImgVerseTitle.count {
            self.ImageSave(Imgcount:Imgcount)
            Imgcount = Imgcount+1
        } else {
            self.sharedImage(sharedUrl: self.ShareImg)
        }
    }
    
    
    func ImageSave(Imgcount:Int) {
        
        let indexPath = IndexPath(row: Imgcount, section: 0)
        
        self.ImageCellView.isPagingEnabled = false
        self.ImageCellView.scrollToItem(at: indexPath, at: UICollectionView.ScrollPosition.centeredHorizontally, animated: true)
        self.ImageCellView.isPagingEnabled = true
         
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.2) {
            self.ImageCell = self.ImageCellView.cellForItem(at: indexPath as IndexPath)  as? ImageCollectionViewCell
            
            let url = URL(fileURLWithPath: NSTemporaryDirectory())
            self.fileURL = url.appendingPathComponent("\(self.ImgVerse[indexPath.row]).png")
            try! self.ImageCell!.ImgFrame.asImage().pngData()?.write(to: self.fileURL)
            
            self.ShareImg.append(self.fileURL)
            self.ImageCreate()
        }
        
    }
    
    
    
    
    func sharedImage(sharedUrl:[URL]) {
        
        let activityViewController = UIActivityViewController(activityItems: sharedUrl, applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop, UIActivity.ActivityType.postToFacebook ]
        
        activityViewController.popoverPresentationController?.sourceRect = self.view.bounds
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.maxY, width: 0, height: 0)
        
        self.present(activityViewController, animated: true, completion: nil)
        activityViewController.completionWithItemsHandler = { activity, success, items, error in
//            FileManager.default.clearTmpDirectory()
        }
    }
    
    

    
    
}




extension CreateImageViewController {
    
    
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
//          return UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
//      }

//      func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//          
////          return CGSize(width: self.ImageCellView.bounds.width, height: self.ImageCellView.bounds.height)
//          return CGSize(width: self.view.bounds.width-10, height: ImgHeight)
//      }

    
     func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
         return  self.ImageApi.count
      }
    
     func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            
        self.ImageCell = (self.ImageCellView.dequeueReusableCell(withReuseIdentifier: "ImageCollectionViewCell", for: indexPath) as! ImageCollectionViewCell)
                
         if self.ImageApi[indexPath.row] == "ADS" {
             self.ImageCell!.ADView.isHidden = false
             self.ImageCell!.ADView.addSubview(ADView)
         } else {
             self.ImageCell!.ADView.isHidden = true
             if FolderImage {
                 self.ImageCell!.Img.image = UIImage(contentsOfFile: self.ImageApi[indexPath.row])
             } else {
                 self.ImageCell!.Img.downloaded(from: ImageApi[indexPath.row])
             }
             
             
             self.ImageCell!.Img.contentMode = (MainTitle == "Wallpapers") ? .scaleAspectFill:.scaleAspectFit
             self.ImageCell!.ShareVu.isHidden = FolderImage
         }
    
         
        return self.ImageCell!
     }
    
    
    
    
    
    
    

    
    
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        
        let pageWidth: Float = Float(ScreenWidth)

        let currentOffset = CGFloat(scrollView.contentOffset.x)
        let targetOffset = targetContentOffset.pointee.x
        var newTargetOffset: Float = 0
         
        if targetOffset > currentOffset-(ScreenWidth/3) {
            newTargetOffset = ceilf(Float(currentOffset) / pageWidth) * pageWidth
        } else {
            newTargetOffset = floorf(Float(currentOffset) / pageWidth) * pageWidth
        }
        
        if newTargetOffset < 0 {
            newTargetOffset = 0
        } else if CGFloat(newTargetOffset) > scrollView.contentSize.width {
            newTargetOffset = Float(scrollView.contentSize.width)
        }

        targetContentOffset.pointee.x = currentOffset
        scrollView.setContentOffset(CGPoint(x: CGFloat(newTargetOffset), y: 0), animated: true)
                
        self.SelectedPath = Int((newTargetOffset / pageWidth))
        
        if self.SelectedPath > 0 && self.SelectedPath == self.originalApi.count {
            self.SelectedPath = self.SelectedPath-1
        }
        
        
        if self.ImageApi[self.SelectedPath] == "ADS" {
            self.ADView.isHidden = false
            self.SlideTitle.text = "Advertisement"
        } else {
            self.ADView.isHidden = true
            self.SlideTitle.text = self.PageTitle
        }
        
        
    }
    
    
    
    
}







//extension CreateImageViewController {
//
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
//          return UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
//      }
//
//      func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//
//            return CGSize(width: 129, height: 115)
//      }
//
//        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
//            return 2
//        }
//
//
//        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
//
//            let cell = (self.ImageCellView.dequeueReusableCell(withReuseIdentifier: "ImageCollectionViewCell", for: indexPath) as! ImageCollectionViewCell)
//
//            cell.ImgHeight.constant = 107
//            cell.ImgWidth.constant = 121
//
//            return cell
//        }
//
//
//    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//
//    }
//
//
//
//}


