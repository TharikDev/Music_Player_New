//
//  RestoreClass.swift
//  NKJV Bible
//
//  Created by ajayprasanth on 25/11/23.
//

import UIKit





class RestoreClass: NSObject {
    
static let shared = RestoreClass()
    
    var SourceVC:UIViewController!
    
    
    
    func paidResult(productID: String, transId: String) {
        
        var transDate: String = ""
        
        if productID == SUBSCRIPTIONID_One_month {
            transDate = Date().oneMonth.string(format: "dd-MM-yyyy")
        } else if productID == SUBSCRIPTIONID_OneYear {
            transDate = Date().oneYearAfter.string(format: "dd-MM-yyyy")
        } else {
            transDate = ""
        }
        
        
        PaymentHistory.sharedInstance.InsertSubscription_Recept(DateString: transDate, SubscriptionId: productID, TransactionId: transId)
         
        DispatchQueue.main.async {
            self.SourceVC.view.makeToast("Paid Succesfully!", duration: 2.0, position: .bottom)
        }
        
        
    }
    
    
    func restoreData_Api() {
        let parameters = ["dev_app_id":push_appid,
                          "udid":Udid,
                          "dev_type":dev_id_type,] as [String : AnyObject]

             NetworkManager.sharedInstance.requestPOSTTestData(urlString: GET_SUBSCRIPTION_RECEPT_DATA,params:parameters,  completion:
                 { (resultDictionary, error) -> () in

                 })
    }
    
    
    
    func restoreData() {
        let DeviceUdid = KeychainService.loadPassword(service: APPNAME_SPLASH, account: "UDID")
                
        if DeviceUdid == nil || DeviceUdid == "" {
            DispatchQueue.main.async {
                self.SourceVC.view.makeToast("User Does not exist", duration: 2.0, position: .bottom)
                // Even if UDID doesn't exist, update icon based on isPurchased flag
                App_Protocol.delegateHomeFuncs?.Verifypay()
                NotificationCenter.default.post(name: NSNotification.Name("UpdateAdVuImg"), object: nil)
            }
        } else {
            PaymentHistory.sharedInstance.GetSubscription_Recept(DeviceUdid: DeviceUdid!)
        }
    }
    
    
}
