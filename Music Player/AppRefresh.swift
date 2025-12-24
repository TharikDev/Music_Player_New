//
//  AppRefresh.swift
//  Music Player
//
//  Created by ajayprasanth on 16/12/24.
//

import Foundation


class AppRefresh: AppRefreshProtocol {
    
    var timer: Timer?
    static var share = AppRefresh()
    
    func AppRefreshInit() {
        timer = Timer.scheduledTimer(timeInterval: 30, target: self, selector: #selector(self.SliderTime), userInfo: nil, repeats: true)
    }
    
    
    func AppRefreshStop() {
        self.timer?.invalidate()
        self.timer = nil
    }
    
    
    @objc func SliderTime() {
        App_Protocol.delegateAppMenu?.RefreshApp()
    }
    
    
}
