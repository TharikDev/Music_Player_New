//
//  NotificationConfig.swift
//  Music Player
//
//  Created by ajayprasanth on 16/05/24.
//

import UIKit
import UserNotifications


class NotificationConfig: NSObject, UNUserNotificationCenterDelegate {
 
    
    
    static let shared = NotificationConfig()

    var Shift1ONCount:Int = 0
    var Shift2ONCount:Int = 0
    var Shift3ONCount:Int = 0
    
         
    
    func updateNotification() {
        let center = UNUserNotificationCenter.current()
            center.getPendingNotificationRequests(completionHandler: { requests in
                if requests.count < 3 {
                    Text_List.sharedInstance.AlertList()
                    self.onLoadNotificationContent(NotifiCount: requests.count)
                }
            })
    }
        
    
    func initNotification() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("error : \(error.localizedDescription)")
            } else {
                DispatchQueue.main.async {
                    if granted {
                        Text_List.sharedInstance.AlertList()
                            self.onRegisterPushNotification()
                        UserDefaults.standard.setValue(true, forKey: "NotificationEnable")
                    } else {
                        UserDefaults.standard.setValue(false, forKey: "NotificationEnable")
                    }
                }
            }
        }
    }
    
    
    
    
    func onRegisterPushNotification() {
        
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
            if success {
                
                //----------------- Testing Purpose ---------------------------------
                UserDefaults.standard.set(0.0, forKey: "LastNotificationTime")

                UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
                //-------------------------------------------------------
                self.onSetLocalNotification()
           
                print(success)
            }
            
             if let error = error {
                print(error.localizedDescription)
            }
        }
    }
    
    
    
    func onSetLocalNotification()
    {
        let center = UNUserNotificationCenter.current()
            center.getPendingNotificationRequests(completionHandler: { requests in
                
                if requests.count < 30 {
                    self.onLoadNotificationContent(NotifiCount: requests.count)
                }
            })
    }
    
    
    func onLoadNotificationContent(NotifiCount:Int) {
        
        DispatchQueue.main.async {
            
            if (NotifiCount % 10 == 0) {
                UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "LastNotificationTime")
            }
            
            if self.Shift1ONCount < 10 {
                self.NotificationCall(ShiftTm: "11:00")
                self.Shift1ONCount = self.Shift1ONCount+1
                
                
            } else if self.Shift2ONCount < 10 {
                self.NotificationCall(ShiftTm: "18:00")
                self.Shift2ONCount = self.Shift2ONCount+1
                                    
                
            } else if self.Shift3ONCount < 10 {
                self.NotificationCall(ShiftTm: "21:00")
                self.Shift3ONCount = self.Shift3ONCount+1
            }
            
        }
        
        
        
    }
    
    
    
    func NotificationCall(ShiftTm:String, QuizTime:Bool = false) {
        var ShiftTime = ShiftTm
        
        
        var RandNum:Int = 0
        
        switch ShiftTm {
        case "11:00":
            RandNum = Int.random(in: 0..<3)
            break
        case "18:00":
            RandNum = Int.random(in: 3..<6)
            break
        default:
            RandNum = Int.random(in: 6..<9)
            break
        }
        
    //Bpl mobiles,  hutch, vodophone,
        
        
        if ShiftTime.count != 5 {
            ShiftTime = DateConfig.shared.dateTimeChangeFormat(str: ShiftTime, inDateFormat:  "hh:mm a", outDateFormat: "HH:mm")
        }
        
        
        
        let hour : Int? = Int(ShiftTime.components(separatedBy: ":")[0])
        let min : Int? = Int(ShiftTime.components(separatedBy: ":")[1])
        
        var lastNotificationTime = Date(timeIntervalSince1970: UserDefaults.standard.double(forKey: "LastNotificationTime"))
                    
        
        if (UserDefaults.standard.double(forKey: "LastNotificationTime") == 0) {
            let gregorian = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian)!
            let now = NSDate()
            var components = gregorian.components([.year, .month, .day, .hour, .minute, .second], from: now as Date)
            components.hour = hour
            components.minute = min
            components.second = 0
            let date = gregorian.date(from: components)!
            lastNotificationTime = date
        }
        else
        {
            let gregorian = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian)!
            let now = lastNotificationTime
            var components = gregorian.components([.year, .month, .day, .hour, .minute, .second], from: now as Date)

            // Change the time to 9:30:00 in your locale
            components.hour = hour
            components.minute = min
            components.second = 0

            let date = gregorian.date(from: components)!
            lastNotificationTime = date
        }
            
            
            let content = UNMutableNotificationContent()
        
        
            content.title = AlertTitle[RandNum]
            content.body = AlertContent[RandNum]
            content.sound = UNNotificationSound(named:UNNotificationSoundName(rawValue: "puzzal Notification.mp3"))
        
            let nextDate = Calendar.current.date(byAdding: .day, value: 1, to: lastNotificationTime)!
            
            let gregorian = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian)!
            let components = gregorian.components([.year, .month, .day, .hour, .minute, .second], from: nextDate as Date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: "DailyNotification\(lastNotificationTime)", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request, withCompletionHandler: { (error) in
                if error != nil {
                    print("SOMETHING WENT WRONG")
                }
                else
                {
                    UserDefaults.standard.set(nextDate.timeIntervalSince1970, forKey: "LastNotificationTime")
                    self.onSetLocalNotification()
                }
            })
    }
    
    
    
}
