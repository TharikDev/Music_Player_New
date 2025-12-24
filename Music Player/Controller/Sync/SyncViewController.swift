//
//  SyncViewController.swift
//  VideoPlayer
//
//  Created by ajayprasanth on 08/02/24.
//

import UIKit

class SyncViewController: UIViewController {

    var SyncCell:SyncTableViewCell!
    @IBOutlet weak var BannerConstrain: NSLayoutConstraint!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.BannerConstrain.constant = (StatusbarHeight > 30 ? 90:70)
        
    }
    
    @IBAction func Dismiss_Action(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
}


extension SyncViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return (320/852)*ScreenHeight
    }
        
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        
        
        switch (indexPath.section) {
        
        case 0:
            self.SyncCell = (tableView.dequeueReusableCell(withIdentifier: "SyncTableViewCell") as! SyncTableViewCell?)
            return self.SyncCell!
            
        case 1:
            self.SyncCell = (tableView.dequeueReusableCell(withIdentifier: "SyncTableViewCell1") as! SyncTableViewCell?)
            
            self.SyncCell.PointsVu.text = "Sync from Mac: \n\n1. Use a USB cable to connect your mobile device to your Mac.\n\n2. Tap on 'Files' and select the Music Player application.\n\n3. Drag the Music from your Mac and drop into the application.\n\n4. Check the mobile app to ensure Music are synced, then safely disconnect your mobile device."
            
            return self.SyncCell!
            
        default: break
        }
        
        return self.SyncCell!
    }
}


