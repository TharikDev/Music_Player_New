//
//  SplashSliderViewController.swift
//  NKJV Bible
//
//  Created by ajayprasanth on 26/05/23.
//



import UIKit

class SplashSliderViewController: UIViewController, UIScrollViewDelegate, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, ProgressViewDelegate {
   
    

    @IBOutlet var WallPaperCollection: UICollectionView!
    @IBOutlet var Pagecontrol: UIPageControl!
    
    @IBOutlet var NextBtn: UIButton!
    @IBOutlet var Skip: UIButton!
    
    @IBOutlet var progressView: ProgressView!
    

    var SplashCell: SplashSliderCell?
    
    private let images = ["slide1", "slide2", "slide3", "slide4", "slide5", "slide6"]
    
    var TitleArray:[String] = ["Welcome to\nMusic app", "Vibrant Music Player", "MP3 Cutter", "Theme Selection", "Sleep-timer", "Speed"]
    
    var ContentArray:[String] = ["Step into a world where every beat finds its perfect echo. Welcome to your ultimate musical journey.", "Sync your soul with the soundwaves. Let our Vibrant Music Player amplify your auditory experience.", "Carve your adored sound. Explore new dimensions of music with MP3 Cutter's precision tools.", "Craft your style, express your vibe. Dive into an array of captivating options with Theme Selection.", "Ease into bedtime bliss with your favorite tunes. Sleep-timer ensures a relaxing and restful night.", "From slow jams to high-speed beats, customize your tempo. Let every track resonate with your momentum."]
    
    var ColorLists = ["1C46B2", "09C5A2", "CF15B6", "8A9406", "9641C7"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
         
        // Do any additional setup after loading the view.
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        self.Pagecontrol.currentPage = 0
        self.Pagecontrol.numberOfPages = ContentArray.count
        
        self.WallPaperCollection.reloadData()
        self.ButtonHide()
        
        UserDefaults.standard.setValue(Date().popupDay.string(format: "dd-MM-yyyy"), forKey: "SharePopup")
//        UserDefaults.standard.setValue("1", forKey: "AppOpenFirst")
    }
    
    
    // MARK:- Collection view Delegate
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
          return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
      }

      func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
            return CGSize(width: ScreenWidth, height: ScreenHeight)
      }
    
        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            return self.TitleArray.count
        }
        
        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            
            self.SplashCell = (self.WallPaperCollection.dequeueReusableCell(withReuseIdentifier: "SplashSliderCell", for: indexPath) as! SplashSliderCell)
            
            
            self.SplashCell!.CollectionMainWidth.constant = ScreenWidth
            self.SplashCell!.SlideImageWidth.constant = ScreenWidth
            
            self.SplashCell!.SlideImage.image = UIImage(named: "slide\(indexPath.row+1)")

            self.SplashCell!.TitleLbl.text = TitleArray[indexPath.row]
            self.SplashCell!.ContentLbl.text = ContentArray[indexPath.row]
                        
            return self.SplashCell!
        }
    
        
    
    
    
    
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        
        
        let pageWidth: Float = Float(ScreenWidth+10) // width + space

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
                  
        let SelectedPath = Int((newTargetOffset / pageWidth))
        self.Pagecontrol.currentPage = SelectedPath
        self.ButtonHide()
        
       }
    
    
    
    func ButtonHide() {
        if self.Pagecontrol.currentPage == TitleArray.count-1 {
            self.Skip.isHidden = true
        } else {
            self.Skip.isHidden = false
        }
        
        self.progressView.value = (self.progressView.maxValue/CGFloat(TitleArray.count))*CGFloat(self.Pagecontrol.currentPage+1)
    }
    
    
    @IBAction func Skip_Action(_ sender: Any) {
        let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayerMainViewController") as! PlayerMainViewController
        self.navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction func Next_Action(_ sender: Any) {
        if self.Pagecontrol.currentPage == TitleArray.count-1 {
            let vc = kStoryboardMainIphone.instantiateViewController(withIdentifier: "PlayerMainViewController") as! PlayerMainViewController
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            Pagecontrol.currentPage = Pagecontrol.currentPage+1
            let indexPath = IndexPath(row: Pagecontrol.currentPage, section: 0)
            DispatchQueue.main.async {
                self.WallPaperCollection.scrollToItem(at: indexPath, at: UICollectionView.ScrollPosition.centeredHorizontally, animated: true)
              }
        }
        self.ButtonHide()
    }
    
    
    
    
    func finishedProgress(forCircle circle: ProgressView) {
            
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
