//
//  Survey_FormViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 24/12/24.
//

import UIKit
import WebKit

class Survey_FormViewController: UIViewController {

    @IBOutlet weak var Banner: UIView!
    @IBOutlet weak var BackIcon: UIImageView!
    @IBOutlet weak var BannerTitle: UILabel!
    @IBOutlet weak var LoaderVu: UIView!
    @IBOutlet weak var webMainVu: UIView!
    
    var activityIndicator: UIActivityIndicatorView?
        
    private lazy var webView = WKWebView()
    private var observation: NSKeyValueObservation?

    
    deinit {
        self.observation = nil
    }
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
            
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1) {
        self.webView = WKWebView(frame: CGRect(x: 0, y: 0, width: self.webMainVu.frame.size.width, height: self.webMainVu.frame.size.height))
            self.webView.scrollView.bounces = false
            self.webView.backgroundColor = .clear
            self.webMainVu.addSubview(self.webView)

            
            let originalUrl =  String(format:"\(survey_form)?survey_id=\(2)&device_type=\(dev_id_type)&package_name=\(bundleID)&app_name=\(APPNAME_SPLASH)&device_id=\(Udid)&device_model=\(platform)&device_name=\(devicename)&app_version=\(appVersion)&os_version=\(deviceVersion)&app_type=iOS&language=\(language)&country_code=\(Country_code)&theme_color=#4299DB&theme_mode=\(NightModeStatus)&width=\(self.webView.frame.width)&height=\(self.webView.frame.height)&is_develop_or_prod=\(developerMode)")
            
            
            let urlString = originalUrl.replacingOccurrences(of: " ", with: "%20")
            self.webView.load(NSURLRequest(url: URL(string: urlString)!) as URLRequest)
            self.observation = self.webView.observe(\WKWebView.estimatedProgress, options: .new) { _, change in
                
                
                if change.newValue == 1.0 {
                    self.LoaderVu.isHidden = true
                }
            }
        }
    }
    

    override func viewDidAppear(_ animated: Bool) {
        if Player.sharedInstance.player?.timeControlStatus == .playing {
            App_Protocol.delegatePlayer?.ReloadMiniplayer()
        } else {
            App_Protocol.delegatePlayer?.RemoveBottomPlayer()
        }
    }
    
    
     
    
    @IBAction func Back(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }

    
}

