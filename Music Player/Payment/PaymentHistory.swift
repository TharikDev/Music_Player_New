//
//  PaymentHistory.swift
//  Audio Bible
//
//  Created by ajayprasanth on 30/04/21.
//

import UIKit
import CoreData



class PaymentHistory: NSObject {
    static let sharedInstance = PaymentHistory()
    
    var PayList:Array<NSDictionary> = []
    var WholeList:Dictionary<String, AnyObject> = [:]
    
    var Enddate: String = ""
    var TransactionId: String = ""
    var StartDate: String = ""
    var product_id:String = ""
    
    
    
    var Appdate: Array<String> = []
    
    
    
    func Verify_PaymentInfo() {
        
        var date = CoreDataModel.sharedInstance.GetEndDate(entity: CDPaymentdateAPI)
        let showDate1 = date.toDate()
        
        if showDate1.isSmallerThan(Date()) {
            Getpayment(completion: {
                
            })
        }
    }
    
    
    
    func paymentInfo() -> Bool {
        var date = CoreDataModel.sharedInstance.GetEndDate(entity: CDPaymentdateAPI)
        
        if date == "" {
            date = Date().string(format: "dd-MM-yyyy")
        }
        
        else {
            let showDate1 = date.toDate()
            if showDate1.isSmallerThan(Date()) && date != UserDefaults.standard.string(forKey: "SavedDate") ?? "" {
                Getpayment(completion: {
                    UserDefaults.standard.setValue(Date().string(format: "dd-MM-yyyy"), forKey: "SavedDate")
                })
            }
        }
        
        let showDate1 = date.toDate()
        
        if showDate1.isGreaterThan(Date()) || (IS_SUBSCRIPTION_ENABLE == 1 && SUBSCRIPTIONID_LifeTime != "" && UserDefaults.standard.string(forKey: "PaymentId") ?? "" == SUBSCRIPTIONID_LifeTime) || ADS_TYPE == 0 {
               return false
            } else {
                return true
            }
    }
    
    
    
    
    
    func paymentInfoVerify() -> Bool {
        var date = CoreDataModel.sharedInstance.GetEndDate(entity: CDPaymentdateAPI)
                if date == "" {
                    date = Date().string(format: "dd-MM-yyyy")
                }
                let showDate1 = GetReceptKey.shared.convertData(date: date)
            
        if showDate1.isGreaterThan(Date()) || (IS_SUBSCRIPTION_ENABLE == 1 && SUBSCRIPTIONID_LifeTime != "" && UserDefaults.standard.string(forKey: "PaymentId") ?? "" == SUBSCRIPTIONID_LifeTime) {
               return false
            } else {
                return true
            }
    }
    
    
    
    
    
    func GetSubscription_Recept(DeviceUdid:String) {
        
        
        let dic:Dictionary<String, AnyObject> = ["dev_app_id": bundleID as AnyObject,
                                                                 "dev_type": "2" as AnyObject,
                                                                 "udid": DeviceUdid as AnyObject]
        NetworkManager.sharedInstance.SubscriptionGetReceipt(urlString: SUBSCRIPTION_GETRECREPT,params:dic,  completion:
                { (resultDictionary, error) -> () in
                    if resultDictionary != nil {
                                                
                        let data = resultDictionary!["data"] as! Dictionary<String, AnyObject>
                        let receiptdata = data["receiptdata"]! as! String
                        
                        let Result = receiptdata.fromBase64()?.components(separatedBy: "--")
                    
                        DispatchQueue.main.async {
                            let restoredProductId = Result![1] as! String
                            
                            // Delete old data first (like InsertSubscription_Recept does on line 157)
                            // This ensures we only have one record and GetEndDate returns the correct date
                            CoreDataModel.sharedInstance.deleteAllData(CDPaymentdateAPI)
                            
                            // Save the context after deletion to ensure it's committed
                            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                                do {
                                    try appDelegate.persistentContainer.viewContext.save()
                                } catch {
                                    print("Error saving context after delete: \(error)")
                                }
                            }
                            
                            CoreDataModel.sharedInstance.saveValidityDate(CDPaymentdateAPI, Enddate: Result![0], TransactionId: Result![2], StartDate: Result![0], product_id: restoredProductId)
                            
                            // Set PaymentId for lifetime products (needed for paymentInfo() to work correctly)
                            // This matches the behavior in StoreManager.handlePurchased() line 235-237
                            if restoredProductId == SUBSCRIPTIONID_LifeTime {
                                UserDefaults.standard.setValue(SUBSCRIPTIONID_LifeTime, forKey: "PaymentId")
                            }
                            
                            // Refresh CoreData context to ensure changes are visible
                            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                                appDelegate.persistentContainer.viewContext.refreshAllObjects()
                            }
                            
                            // Use same delay as purchase flow (0.5s) to ensure CoreData save is complete
                            // This matches MusicPlayerIAPView.handlePurchase() line 266
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                var date = CoreDataModel.sharedInstance.GetEndDate(entity: CDPaymentdateAPI)
                                
                                // Debug: Print the date to verify it's being read correctly
                                print("Restore - Date from CoreData: \(date)")
                                
                                // Use same date conversion method as paymentInfo() uses (toDate extension)
                                let showDate1 = date.toDate()
                                
                                print("Restore - Converted date: \(showDate1), Current date: \(Date())")
                                print("Restore - Is greater than today: \(showDate1.isGreaterThan(Date()))")
                                
                                if showDate1.isGreaterThan(Date()) {
                                    UIApplication.shared.keyWindow?.rootViewController!.view.makeToast("Restored successfully!", duration: 2.0, position: .bottom)
                                    App_Protocol.delegateHomeFuncs?.Verifypay()
                                    // Also post notification to ensure update happens even if delegate is nil
                                    // This is critical for restore flow since CoreData is updated here
                                    NotificationCenter.default.post(name: NSNotification.Name("UpdateAdVuImg"), object: nil)
                                } else {
                                    UIApplication.shared.keyWindow?.rootViewController!.view.makeToast("subscription expired", duration: 2.0, position: .bottom)
                                    // Even if expired, update the icon based on current state
                                    App_Protocol.delegateHomeFuncs?.Verifypay()
                                    NotificationCenter.default.post(name: NSNotification.Name("UpdateAdVuImg"), object: nil)
                                }
                            }
                        }
                    } else {
                        // API call failed - still update icon based on isPurchased flag
                        // This ensures icon updates even if API fails
                        DispatchQueue.main.async {
                            App_Protocol.delegateHomeFuncs?.Verifypay()
                            NotificationCenter.default.post(name: NSNotification.Name("UpdateAdVuImg"), object: nil)
                        }
                    }
            })
    }
    
    
    
    
    
    
    func InsertSubscription_Recept(DateString:String,SubscriptionId:String,TransactionId:String) {
                
        KeychainService.removePassword(service: APPNAME_SPLASH, account: "UDID")
        
        
        CoreDataModel.sharedInstance.deleteAllData(CDPaymentdateAPI)
        CoreDataModel.sharedInstance.saveValidityDate(CDPaymentdateAPI, Enddate: DateString, TransactionId: TransactionId, StartDate: DateString, product_id: SubscriptionId)
        
        KeychainService.savePassword(service: APPNAME_SPLASH, account: "UDID", data: Udid)
        
        let ResultString = "\(DateString)--\(SubscriptionId)--\(TransactionId)"
        let value = ResultString.toBase64()
        let parameters:Dictionary<String, AnyObject> = ["dev_app_id": bundleID as AnyObject,
                                                         "dev_type": "2" as AnyObject,
                                                         "udid": Udid as AnyObject,
                                                         "receipt_data": value as AnyObject]
        
        NetworkManager.sharedInstance.SubscriptionInsertReceipt(urlString: SUBSCRIPTION_INSERT, params: parameters,  completion:
                { (resultDictionary, error) -> () in
                    if resultDictionary != nil {
                        DispatchQueue.main.async {
                            UIApplication.shared.keyWindow?.rootViewController!.view.makeToast("Paid successfully", duration: 2.0, position: .bottom)
                        }
                    }
            })
    }
    
    
    
    
    
    func Getpayment(completion:@escaping () -> ()) {
        NetworkManager.sharedInstance.GetPay_History(url: API_VERIFY_RECEIPT, completion:{ (resultDictionary, error) -> () in
                        
            
            if resultDictionary != nil {
                if resultDictionary!.count > 3 {
                    self.product_id.removeAll()
                    self.Appdate.removeAll()
                    var product:[String] = []
                    if resultDictionary != nil  {
                          self.WholeList = resultDictionary?["receipt"] as! Dictionary<String, AnyObject>
                          self.PayList = self.WholeList["in_app"] as! Array<NSDictionary>
                                        
                        for i in 0..<self.PayList.count {
                            let dic = self.PayList[i] as! Dictionary<String, AnyObject>
                            let purchacedate = dic.stringValueForKey("original_purchase_date").components(separatedBy: " ")
                            
                            if dic.stringValueForKey("product_id") == SUBSCRIPTIONID_LifeTime {
                                UserDefaults.standard.setValue(SUBSCRIPTIONID_LifeTime, forKey: "PaymentId")
                                self.product_id = dic.stringValueForKey("product_id")
                            } else {
                                self.product_id = dic.stringValueForKey("product_id")
                            }
                            self.TransactionId = dic.stringValueForKey("original_transaction_id")
                            self.StartDate = dic.stringValueForKey("original_purchase_date")
                            product.append(self.product_id)
                            self.Appdate.append(purchacedate[0])
                          }
                        
                        let dateFormatter = DateFormatter()
                        dateFormatter.dateFormat = "yyyy-MM-dd"
                        
                        let DicTionaryArray = self.PayList.sorted(by: { dateFormatter.date(from:($0 as! Dictionary<String, AnyObject>).stringValueForKey("original_purchase_date").components(separatedBy: " ")[0])!.compare(dateFormatter.date(from:($1 as! Dictionary<String, AnyObject>).stringValueForKey("original_purchase_date").components(separatedBy: " ")[0])!) == .orderedDescending })
                        

//                        self.DateOrder(DateArray: self.Appdate)
                        self.DateOrder(DicArray: DicTionaryArray)
                        completion()
                    }
                } else {
                    completion()
                }
            } else {
                completion()
            }
            
        })
    }
    
        
    func DateConvert(dateString:String) -> Date {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let date = dateFormatter.date(from: dateString)
        return date!
    }
    

//    func DateOrder(DateArray:Array<String>) {
        func DateOrder(DicArray:[NSDictionary]) {
            
            let Dic = DicArray[0]  as! Dictionary<String, AnyObject>
            
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
            
            
            let Current_Date = Dic.stringValueForKey("original_purchase_date").components(separatedBy: " ")
            self.product_id = Dic.stringValueForKey("product_id")
            
            
        if self.product_id == SUBSCRIPTIONID_One_month {
            let next1Year = Calendar.current.date(byAdding: .day, value: 30, to: self.DateConvert(dateString: Current_Date[0]))
            self.Enddate = next1Year!.string(format: "dd-MM-yyyy")
        } else if self.product_id == sub_identifier_oneyear {
            let next1Year = Calendar.current.date(byAdding: .day, value: 365, to: self.DateConvert(dateString: Current_Date[0]))
            self.Enddate = next1Year!.string(format: "dd-MM-yyyy")
        } else {
            
        }
            
        self.saveEndDAte()
        NotificationCenter.default.post(name: Notification.Name("ReloadTable"), object: nil)
    }
    
    func saveEndDAte() {
         CoreDataModel.sharedInstance.deleteAllData(CDPaymentdateAPI)
            guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
            let managedContext = appdelegate.persistentContainer.viewContext
            let userEntity = NSEntityDescription.entity(forEntityName: CDPaymentdateAPI, in: managedContext)
            let user = NSManagedObject(entity: userEntity!, insertInto: managedContext)
                           
                    user.setValue(self.Enddate, forKey: "endDate")
                    user.setValue(self.TransactionId, forKey: "transactionId")
                    user.setValue(self.StartDate, forKey: "startDate")
                    user.setValue(self.product_id, forKey: "productId")
        
                   let parameters = ["udid":Udid,
                                     "dev_app_id":push_appid,
                                     "dev_type":dev_id_type,
                                     "receipt_data": GetReceptKey.shared.ReceptId() ] as [String : AnyObject]
                    do {
                        try managedContext.save()
                        NetworkManager.sharedInstance.requestPOSTTestData(urlString: SUBSCRIPTION_API,params:parameters,  completion:
                            { (resultDictionary, error) -> () in
                             
                            })
                } catch let error  as NSError {
                    print("Could not save: \(error),\(error.userInfo)")
            }
    }
    

    
    
}



