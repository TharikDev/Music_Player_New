//
//  Loader.swift
//  Music Player
//
//  Created by ajayprasanth on 27/09/24.
//

import UIKit

class Loader: UIView {
    
    
    var LoaderIndicator:UIActivityIndicatorView!
    var LoaderLbl:UILabel!
    
    func Load(sourceL:UIViewController, lodertxt:String = "Loading...") {
        
        self.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        self.LoaderIndicator = UIActivityIndicatorView(frame: CGRect(x: (ScreenWidth/2)-20, y: (ScreenHeight/2)-20, width: 40, height: 40))
        self.LoaderIndicator.style = .large
        self.LoaderIndicator.color =  .white
        self.addSubview(self.LoaderIndicator)
        self.LoaderIndicator.startAnimating()
        
        
        
        self.LoaderLbl = UILabel(frame: CGRect(x: (ScreenWidth/2)-60, y: (ScreenHeight/2)+25, width: 120, height: 40))
        self.LoaderLbl.text = lodertxt
        self.LoaderLbl.textAlignment = .center
        self.LoaderLbl.textColor = .white
        self.addSubview(self.LoaderLbl)
        
        
        DispatchQueue.main.async {
            self.frame = CGRect(x: 0, y: 0, width: ScreenWidth, height: ScreenHeight)
            sourceL.view.addSubview(self)
        }
    }
    
    func close() {
        self.removeFromSuperview()
    }
}


