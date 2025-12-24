//
//  PremiumPayViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 20/11/24.
//

import UIKit
import StoreKit


class PremiumPayViewController: UIViewController, SKPaymentTransactionObserver, SKProductsRequestDelegate {

    
     
    @IBOutlet var One_MonthVu: UIView!
    @IBOutlet var Life_MonthVu: UIView!
    @IBOutlet var YearVu: UIView!
    @IBOutlet var Summery: UITextView!
    @IBOutlet var OfferLbl: UILabel!
    
    
    @IBOutlet var One_MonthVuTxt: UILabel!
    @IBOutlet var Life_TimeTxt: UILabel!
    @IBOutlet var YearVuTxt: UILabel!
    
    @IBOutlet var RealLifetimePrice: UILabel!
    @IBOutlet var RealOneyearPrice: UILabel!
    @IBOutlet var RealOneMonthPrice: UILabel!
    
    
    @IBOutlet var One_MonthSubTxt: UILabel!
    @IBOutlet var Life_TimeSubTxt: UILabel!
    @IBOutlet var YearSubTxt: UILabel!
    
    
//    @IBOutlet var ContinueSubTxt: UILabel!
    
    @IBOutlet var OneMonthIndicator: UIActivityIndicatorView!
    @IBOutlet var OneYearIndicator: UIActivityIndicatorView!
    @IBOutlet var LifeTimeIndicator: UIActivityIndicatorView!
    
    
    
    @IBOutlet weak var RestoreBtn:UIButton!
    @IBOutlet var PurchasedVu: UIView!
    
    
    var productSelected:Int = 1
    var LoaderVu = Music_Player.Loader()
//    var PriductIDArray = [SUBSCRIPTIONID_One_month , SUBSCRIPTIONID_OneYear, SUBSCRIPTIONID_LifeTime]
    let PriductIDArray: Set<String> = [SUBSCRIPTIONID_One_month , SUBSCRIPTIONID_OneYear, SUBSCRIPTIONID_LifeTime]
    
    var Product_title: Array<String> = []
    var productsRequest = SKProductsRequest()
    var iapProducts = [SKProduct]()
//    var iapProducts1 = [SKProduct]()
//    var iapProducts2 = [SKProduct]()
    var transDate = ""
    var transId = ""
    var Price1: String = UserDefaults.standard.string(forKey: "PriceTag1") ?? ""
    var Price2: String = UserDefaults.standard.string(forKey: "PriceTag2") ?? ""
    var Price3: String = UserDefaults.standard.string(forKey: "PriceTag3") ?? ""
    var PRODUCT_ID = ""
    var productID = ""
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.One_MonthVu.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        self.YearVu.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        self.Life_MonthVu.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        
        
        self.Life_MonthVu.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        self.One_MonthVu.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        self.YearVu.backgroundColor = PrimaryColor
        self.OfferLbl.backgroundColor = PrimaryColor
        self.OfferLbl.layer.cornerRadius = 5
        self.OfferLbl.layer.masksToBounds = true
        
        self.setupLabel()
        
        
//        if NetworkManager.sharedInstance.isConnectedToInternet() {
//            if IS_SUBSCRIPTION_ENABLE == 1 {
//                self.Callapi(i:0)
//            }
//        }
         
        self.PurchasedVu.backgroundColor = PrimaryColor
        
        // Do any additional setup after loading the view.
    }
    
    
 
    func setupLabel() {
        
        let str = "After the 3-day free trial, this subscription auto-renews at the end of each plan and will be charged to your Apple ID account unless cancelled 24 hours in advance. You may manage your subscriptions and turn off the auto-renewal by going to your Account Settings. No cancellation of the current subscription is allowed during the active subscription period. Please note that refunds are not available for any unused portion of the subscription period. Additionally, if you start a subscription during a free trial, any remaining trial time will be forfeited. By subscribing, you agree to our Terms of Use and Privacy Policy."
        
        let attributedString = NSMutableAttributedString(string: str)
        var foundRange = attributedString.mutableString.range(of: "Terms of Use")

        let style = NSMutableParagraphStyle()
        style.alignment = NSTextAlignment.justified
        
        
        attributedString.addAttribute(NSAttributedString.Key.link, value: TermsURL, range: foundRange)
        foundRange = attributedString.mutableString.range(of: "Privacy Policy")
        attributedString.addAttribute(NSAttributedString.Key.link, value: PrivacyURL, range: foundRange)
        attributedString.addAttribute(.paragraphStyle, value: style, range: foundRange)
        
        
        Summery.isEditable = false
        Summery.attributedText = attributedString
        Summery.textColor = UIColor.white.withAlphaComponent(0.5)
        Summery.linkTextAttributes = [NSAttributedString.Key.foregroundColor : PrimaryColor]
        
        if kIpad {
            Summery.font = UIFont.systemFont(ofSize: 20)
        } else {
            Summery.font = UIFont.systemFont(ofSize:10)
        }
        
    }
    
    
    
    
    @IBAction func SelectionAction_Action(_ sender: UIButton) {
        
        self.One_MonthVu.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        self.YearVu.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        self.Life_MonthVu.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        
        self.One_MonthVu.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        self.YearVu.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        self.Life_MonthVu.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        self.OfferLbl.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        
        self.productSelected = sender.tag
        
        UIView.animate(withDuration: 0.2, animations: {
            switch sender.tag {
            case 0:
                self.One_MonthVu.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
                self.One_MonthVu.backgroundColor = PrimaryColor
//                self.ContinueSubTxt.text = "3 days free trial, Then \(self.One_MonthSubTxt.text ?? "")"
            case 1:
                self.Life_MonthVu.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
                self.Life_MonthVu.backgroundColor = PrimaryColor
//                self.ContinueSubTxt.text = "Pay once, Unlock forever"
            default:
                self.YearVu.backgroundColor = PrimaryColor
                self.OfferLbl.backgroundColor = PrimaryColor
                self.YearVu.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
//                self.ContinueSubTxt.text = "3 days free trial, Then \(self.YearSubTxt.text ?? "")"
            }
        })
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        self.One_MonthVuTxt.text = UserDefaults.standard.string(forKey: "PriceTag1") ?? ""
        self.Life_TimeTxt.text = UserDefaults.standard.string(forKey: "PriceTag3") ?? ""
        self.YearVuTxt.text = UserDefaults.standard.string(forKey: "PriceTag2") ?? ""
        self.Life_TimeSubTxt.text = "Pay once,\nUnlock forever"
         
        UserDefaults.standard.setValue(true, forKey: "PremiumPayViewed")
        
        
        if self.Life_TimeTxt.text == "" {
            self.OneMonthIndicator.isHidden = false
            self.OneYearIndicator.isHidden = false
            self.LifeTimeIndicator.isHidden = false
            
            self.OneMonthIndicator.startAnimating()
            self.OneYearIndicator.startAnimating()
            self.LifeTimeIndicator.startAnimating()
        } else {
            self.OneMonthIndicator.isHidden = true
            self.OneYearIndicator.isHidden = true
            self.LifeTimeIndicator.isHidden = true
        }
        
     
        self.fetchAvailableProducts()
        
        self.resetValue()
    }
    

    
    override func viewDidAppear(_ animated: Bool) {
        UserDefaults.standard.setValue(true, forKey: "AppOpenAdd")
    }
    
    
    
    
    
    @IBAction func Back(_ sender: Any) {
        self.dismiss(animated: true)
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.2) {
            loaderProgress.shared.callVu(SourceVu: (UIApplication.shared.keyWindow?.rootViewController)!)
        }
    }
    
    
    
    @IBAction func Restore_Action(_ sender: Any) {
        RestoreClass.shared.restoreData_Api()
            if NetworkManager.sharedInstance.isConnectedToInternet() {
                self.LoaderVu.Load(sourceL: self)
                SKPaymentQueue.default().add(self)
                SKPaymentQueue.default().restoreCompletedTransactions()
            } else {
                DispatchQueue.main.async {
                    self.view.makeToast("No internet connection", duration: 2.0, position: .bottom)
                }
            }
        }
    
    
    @IBAction func Continue_Action(_ sender: UIButton) {
        
        if iapProducts.count == 0 {
            self.view.makeToast("Please wait for few secs..", duration: 2.0, position: .bottom)
            DispatchQueue.main.async {
                self.fetchAvailableProducts()
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
                    if self.iapProducts.count == 0 {
                        self.view.makeToast("Poor Network Connection", duration: 2.0, position: .bottom)
                    }
                }
            }
        } else {
            self.Payment_Action(SelectedProduct: sender.tag)
        }
    }
    
    
    
    func Payment_Action(SelectedProduct:Int) {
        UIView.animate(withDuration: 0.2, animations: {
            self.PurchasedVu.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            },
            completion: { _ in
                UIView.animate(withDuration: 0.2, animations: {
                    self.PurchasedVu.transform = CGAffineTransform.identity
                })
            })
         
        switch self.productSelected {
        case 1:
            let SelectedProduct = iapProducts.filter({$0.productIdentifier == SUBSCRIPTIONID_LifeTime})
            purchaseProduct(product: SelectedProduct[0])
        case 2:
            let SelectedProduct = iapProducts.filter({$0.productIdentifier == SUBSCRIPTIONID_OneYear})
            purchaseProduct(product: SelectedProduct[0])
        default:
            let SelectedProduct = iapProducts.filter({$0.productIdentifier == SUBSCRIPTIONID_One_month})
            purchaseProduct(product: SelectedProduct[0])
        }
        
    }
    

    
    

}


extension  PremiumPayViewController {
        
    
    
    func sixmonth(_ enable:Bool = false) {
                 
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            PRODUCT_ID = SUBSCRIPTIONID_One_month
            self.LoaderVu.Load(sourceL: self)
              if iapProducts.count > 0 {
                    purchaseProduct(product: iapProducts[0])
              } else {
//                  self.checkNetworkStatus()
                  self.fetchAvailableProducts()
                  DispatchQueue.main.async {
                      self.LoaderVu.close()
                      self.view.makeToast("Please wait for few secs..", duration: 2.0, position: .bottom)
                  }
                  DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
                      if enable {
                          self.view.makeToast("Poor Network Connection", duration: 2.0, position: .bottom)
                      } else {
                          self.sixmonth(true)
                      }
                  }
              }
        } else {
            DispatchQueue.main.async {
                self.view.makeToast("No internet connection", duration: 2.0, position: .bottom)
            }
        }
    }
    
    
    
    
    func OneYear(_ enable:Bool = false) {
        
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            PRODUCT_ID = SUBSCRIPTIONID_OneYear
            self.LoaderVu.Load(sourceL: self)
//              if iapProducts1.count > 0 {
//                    purchaseProduct(product: iapProducts1[0])
//              } else {
//                  self.checkNetworkStatus()
                  self.fetchAvailableProducts()
                  self.LoaderVu.close()
                  DispatchQueue.main.async {
                      self.LoaderVu.close()
                      self.view.makeToast("Please wait for few secs..", duration: 2.0, position: .bottom)
                  }
 
                  DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
                      if enable {
                          self.view.makeToast("Poor Network Connection", duration: 2.0, position: .bottom)
                      } else {
                          self.OneYear(true)
                      }
                  }
//              }
        } else {
            DispatchQueue.main.async {
                self.view.makeToast("No internet connection", duration: 2.0, position: .bottom)
            }
        }
        
    }
    
    
    
    
    
    
    func threemonth(_ enable:Bool = false) {
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            PRODUCT_ID = SUBSCRIPTIONID_LifeTime
            self.LoaderVu.Load(sourceL: self)
//              if iapProducts2.count > 0 {
//                    purchaseProduct(product: iapProducts2[0])
//              } else {
//                  self.checkNetworkStatus()
                  self.fetchAvailableProducts()
                  DispatchQueue.main.async {
                      self.LoaderVu.close()
                      self.view.makeToast("Please wait for few secs..", duration: 2.0, position: .bottom)
                  }

                  DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+2.0) {
                      if enable {
                          self.view.makeToast("Poor Network Connection", duration: 2.0, position: .bottom)
                      } else {
                          self.threemonth(true)
                      }
                  }
//              }
        } else {
            self.view.makeToast("No internet connection", duration: 2.0, position: .bottom)
        }
    }
    
    
    
//    func checkNetworkStatus() {
//        if IS_SUBSCRIPTION_ENABLE == 1 {
//            self.Callapi(i:0)
//        }
//    }
    
    
    
    
    
    
    
    
    func paymentQueue(_ queue: SKPaymentQueue,
                      restoreCompletedTransactionsFailedWithError error: Error) {
        
        self.LoaderVu.close()
    }
    
    
    
    func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) {
        var purchasedItemIDs = [AnyHashable]()
        
        
        if purchasedItemIDs.count == 0 {
            dismiss(animated: false, completion: nil)
            RestoreClass.shared.restoreData()
        }
         
        
      for transaction in queue.transactions {
            let productID = transaction.payment.productIdentifier
            purchasedItemIDs.append(productID)
        }
        self.LoaderVu.close()
    }
    
    
    
    func paymentQueue(_ queue: SKPaymentQueue, shouldAddStorePayment payment: SKPayment, for product: SKProduct) -> Bool {
      return true
    }
    
    
    
    //StoreKit protocol method. Called when the AppStore responds
    func productsRequest(request: SKProductsRequest, didReceiveResponse response: SKProductsResponse) {
        var item = response.products
    }
    
    
    
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        
        
        for transaction:AnyObject in transactions {

            if let trans = transaction as? SKPaymentTransaction {
                

                switch trans.transactionState {
                case .purchased:
                    
                    
                    if let paymentTransaction = transaction as? SKPaymentTransaction {
                        SKPaymentQueue.default().finishTransaction(paymentTransaction)
                    }

                    if productID == PRODUCT_ID {

                        let dateFormatter = DateFormatter()
                        dateFormatter.dateStyle = .full
                        dateFormatter.timeStyle = .none
                        dateFormatter.locale = Locale.current
                        self.transDate = dateFormatter.string(from: trans.transactionDate!)
                        self.transId = trans.transactionIdentifier!
                        UserDefaults.standard.set(true, forKey: "isPurchased")
                        self.LoaderVu.close()
 
                        if productID == SUBSCRIPTIONID_One_month {
                            self.transDate = Date().oneMonth.string(format: "dd-MM-yyyy")
                        } else if productID == SUBSCRIPTIONID_OneYear {
                            self.transDate = Date().oneYearAfter.string(format: "dd-MM-yyyy")
                        } else {
                            self.transDate = Date().threemonthAfter.string(format: "dd-MM-yyyy")
                        }
                        
                        PaymentHistory.sharedInstance.InsertSubscription_Recept(DateString: self.transDate, SubscriptionId: productID, TransactionId: self.transId)
                        
                        DispatchQueue.main.async {
                            self.dismiss(animated: false, completion: nil)
                        }

                    }
                case .failed:
                    SKPaymentQueue.default().finishTransaction(transaction as! SKPaymentTransaction)
                    UIApplication.shared.keyWindow?.rootViewController!.view.makeToast("Something went wrong", duration: 2.0, position: .center)
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1.5) {
                        self.LoaderVu.close()
                    }
                         
                case .restored:
                    SKPaymentQueue.default().finishTransaction(transaction as! SKPaymentTransaction)
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1.5) {
                        self.navigationController?.popViewController(animated: true)
                    }
                    self.LoaderVu.close()
                default: break
                }
            }
        }
    }
    
            
    
    
    
    
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        DispatchQueue.main.async {
            
            
        if response.products.count > 0 {

            let purchasingProduct = response.products as [SKProduct]
            self.Product_title = purchasingProduct.map({$0.productIdentifier})
            let numberFormatter = NumberFormatter()
            numberFormatter.formatterBehavior = .behavior10_4
            numberFormatter.numberStyle = .currency
            
            self.iapProducts = response.products
            
            
            for item in purchasingProduct {
                
                numberFormatter.locale = item.priceLocale
                
                if item.productIdentifier == SUBSCRIPTIONID_One_month {
                    if self.Price1 == "" {
                        if let price = numberFormatter.string(from: item.price) {
                            self.Price1 = price
                        }
                        self.One_MonthVuTxt.text = self.Price1
                        self.OneMonthIndicator.isHidden = true
                        UserDefaults.standard.setValue(self.Price1, forKey: "PriceTag1")
                        
                    } else {
                        UserDefaults.standard.setValue(numberFormatter.string(from: item.price)!, forKey: "PriceTag1")
//                        self.iapProducts = response.products
                    }
                    self.resetValue()
                }
                
                
                if item.productIdentifier == SUBSCRIPTIONID_OneYear {
                    if self.Price2 == "" {
                        if let price = numberFormatter.string(from: item.price) {
                            self.Price2 = price
                        }
                        self.YearVuTxt.text = self.Price2
                        self.OneYearIndicator.isHidden = true
                        UserDefaults.standard.setValue(self.Price2, forKey: "PriceTag2")
                    } else {
                        UserDefaults.standard.setValue(numberFormatter.string(from: item.price)!, forKey: "PriceTag2")
//                        self.iapProducts1 = response.products
                    }
                    self.resetValue()
                }
                
                
                
                if item.productIdentifier == SUBSCRIPTIONID_LifeTime {
                    
                    if self.Price3 == "" {
                        if let price = numberFormatter.string(from: item.price) {
                            self.Price3 = price
                        }
                        self.Life_TimeTxt.text = self.Price3
                        self.LifeTimeIndicator.isHidden = true
                        UserDefaults.standard.setValue(self.Price3, forKey: "PriceTag3")
                        
                    } else {
                        UserDefaults.standard.setValue(numberFormatter.string(from: item.price)!, forKey: "PriceTag3")
//                        self.iapProducts2 = response.products
                    }
                    self.resetValue()
                  }
                }
            
            }
        }

        DispatchQueue.main.async {
            self.SubValue_Action()
        }
        
            
    }
    
    
    
    // ==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>
    // ==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>
    
    
    func StrikeCalculation(Value:Float, percentage:Float) -> Int {
        return Int((Value/(100-percentage))*100)
    }
    
    func resetValue() {
            DispatchQueue.main.async {
                
                var Symbol: String = ""
                if self.Price1 != "" && sub_identifier_onemonth_value != "" {
                    
                    let R1:Int = self.StrikeCalculation(Value: Float(self.Price1.strippedtext) ?? 0.0, percentage: Float(sub_identifier_onemonth_value) ?? 0.0)
                    
                    Symbol = self.Price1.replacingOccurrences(of: self.Price1.strippedtext, with: "")
                    let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: "\(Symbol)\(R1).00")
                        attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                    
                    self.RealOneMonthPrice.attributedText = attributeString
                }
                
                if self.Price2 != "" && sub_identifier_oneyear_value != "" {
                    let R1:Int = self.StrikeCalculation(Value: Float(self.Price2.strippedtext) ?? 0.0, percentage: Float(sub_identifier_oneyear_value) ?? 0.0)
                    
                    let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: "\(Symbol)\(R1).00")
                        attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                    
                    self.RealOneyearPrice.attributedText = attributeString
                }
                
                
                if self.Price3 != "" && sub_identifier_lifetime_value != "" {
                    let R1:Int = self.StrikeCalculation(Value: Float(self.Price3.strippedtext) ?? 0.0, percentage: Float(sub_identifier_lifetime_value) ?? 0.0)
                     
                    let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: "\(Symbol)\(R1).00")
                        attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSRange(location: 0, length: attributeString.length))
                    
                    self.RealLifetimePrice.attributedText = attributeString
                }
                
            }
    }
    
    
    
    // ==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>
    // ==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>==>
    
    
    func SubValue_Action() {
        
        DispatchQueue.main.async {
            if let PT2 = UserDefaults.standard.string(forKey: "PriceTag2") {
                if let subvalue = Double(PT2.strippedtext) {
                    let Symbol = self.Price2.replacingOccurrences(of: self.YearVuTxt.text!.strippedtext, with: "")
                    self.YearSubTxt.text = String(format: "\(Symbol)%.2f/ week",(subvalue/53))
                } else{
                    self.YearSubTxt.text = ""
                }
            } else {
                self.YearSubTxt.text = ""
            }
            
                    
            if let PT1 = UserDefaults.standard.string(forKey: "PriceTag1") {
                if let subvalue = Double(PT1.strippedtext) {
                    let Symbol = self.Price1.replacingOccurrences(of: self.One_MonthVuTxt.text!.strippedtext, with: "")
                    self.One_MonthSubTxt.text = String(format: "\(Symbol)%.2f/ week",(subvalue/4))
                } else{
                    self.One_MonthSubTxt.text = ""
                }
            } else {
                self.One_MonthSubTxt.text = ""
            }
//            self.ContinueSubTxt.text = "3 days free trial, Then \(self.YearSubTxt.text ?? "")"
        }
    }

    
    
    func checkTrialEligibility(for product: SKProduct) {
        if let discount = product.introductoryPrice {
            print("Free trial available for \(discount.subscriptionPeriod.unit.rawValue) \(discount.subscriptionPeriod.numberOfUnits)")
        }
    }
    
    
    
//    func Callapi(i:Int) {
//        if i <= 2 {
//            self.callingApi(i:i)
//            self.resetValue()
//        }
//    }
    
    func callingApi(i:Int) {
        self.fetchAvailableProducts()
    }
    
    
    // MARK: - Fetch all available IAP products which is created in iTunes connect.
    func fetchAvailableProducts() {
        productsRequest = SKProductsRequest(productIdentifiers: PriductIDArray)
        productsRequest.delegate = self
        productsRequest.start()
    }
    
    
    
    // MARK: - Make purchase of a product
        func canMakePurchases() -> Bool {
            return SKPaymentQueue.canMakePayments()
        }
        
        func purchaseProduct(product: SKProduct) {
            if self.canMakePurchases() {
                let payment = SKPayment(product: product)
                SKPaymentQueue.default().add(self)
                SKPaymentQueue.default().add(payment)
                productID = product.productIdentifier
                
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+10) {
                    self.LoaderVu.close()
                    
                }
                
            }
        }
    
    
    
}
