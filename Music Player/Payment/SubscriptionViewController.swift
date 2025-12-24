//
//  SubscriptionViewController.swift
//  Music Player
//
//  Created by ajayprasanth on 08/03/24.
//

import UIKit
import StoreKit


class SubscriptionViewController: UIViewController, SKPaymentTransactionObserver, SKProductsRequestDelegate {

    @IBOutlet var Three_MonthVu: UIView!
    @IBOutlet var Six_MonthVu: UIView!
    @IBOutlet var YearVu: UIView!
    
    @IBOutlet var Three_MonthLbl: UILabel!
    @IBOutlet var Six_MonthLbl: UILabel!
    @IBOutlet var YearLbl: UILabel!
    
    
    @IBOutlet var Three_MonthTxt: UILabel!
    @IBOutlet var Six_MonthVuTxt: UILabel!
    @IBOutlet var YearVuTxt: UILabel!
    
    @IBOutlet var Three_MonthSubTxt: UILabel!
    @IBOutlet var Six_MonthVuSubTxt: UILabel!
    @IBOutlet var YearVuSubTxt: UILabel!
        
        
    @IBOutlet var OneYearIndicator: UIActivityIndicatorView!
    @IBOutlet var threeMonthIndicator: UIActivityIndicatorView!
    @IBOutlet var sixMonthIndicator: UIActivityIndicatorView!
    
    
    @IBOutlet var ViewConstrainHeight: NSLayoutConstraint!
     
    
    @IBOutlet weak var RestoreBtn:UIButton!
    
//    @IBOutlet var LoaderVu: UIView!
    @IBOutlet var PurchasedVu: UIView!
    @IBOutlet var Demos: UIStackView!
    @IBOutlet var Summery: UITextView!
    
    
    @IBOutlet var SavingsLbl: UILabel!
    @IBOutlet var Offer: UIView!
    
    
    
    
    var PriductIDArray = [SUBSCRIPTIONID_One_month , SUBSCRIPTIONID_OneYear, SUBSCRIPTIONID_LifeTime]
    
    var Product_title: Array<String> = []
    var productsRequest = SKProductsRequest()
    var iapProducts = [SKProduct]()
    var iapProducts1 = [SKProduct]()
    var iapProducts2 = [SKProduct]()
    var transDate = ""
    var transId = ""
    var Price1: String = UserDefaults.standard.string(forKey: "PriceTag1") ?? ""
    var Price2: String = UserDefaults.standard.string(forKey: "PriceTag2") ?? ""
    var Price3: String = UserDefaults.standard.string(forKey: "PriceTag3") ?? ""
    var PRODUCT_ID = ""
    var productID = ""
    
    
    
    
    var LoaderVu = Music_Player.Loader()
    var productSelected:Int = 1
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.PurchasedVu.backgroundColor = PrimaryColor
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        App_Protocol.delegatePlayer?.minimisePlayer()
        RestoreClass.shared.SourceVC = self
        
        DispatchQueue.main.asyncAfter(deadline: .now()+0.3, execute: {
            self.Reset()
            
            self.YearVu.roundCorner(Selected: true, corner: 7,color: PrimaryColor)
            self.YearVuTxt.textColor = UIColor.white
            self.YearLbl.textColor = UIColor.white
            self.YearVuSubTxt.isHidden = false
            
        })
    
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            if IS_SUBSCRIPTION_ENABLE == 1 {
                self.Callapi(i:0)
            }
        }
        
                
        
        self.Three_MonthTxt.text = UserDefaults.standard.string(forKey: "PriceTag3") ?? ""
        self.Six_MonthVuTxt.text = UserDefaults.standard.string(forKey: "PriceTag1") ?? ""
        self.YearVuTxt.text = UserDefaults.standard.string(forKey: "PriceTag2") ?? ""
        

        self.SubValue_Action()
        
        if self.Three_MonthTxt.text != "" {
            self.threeMonthIndicator.isHidden = true
        }
        if self.Six_MonthVuTxt.text != "" {
            self.sixMonthIndicator.isHidden = true
        }
        if self.YearVuTxt.text != "" {
            self.OneYearIndicator.isHidden = true
        } else {
            self.SavingsLbl.isHidden = false
            self.Offer.isHidden = false
        }
        
        self.Summery.alpha = 0.6
        self.setupLabel()
        
    }
    
    
    func SubValue_Action() {
        
        DispatchQueue.main.async {
            if let PT2 = UserDefaults.standard.string(forKey: "PriceTag2") {
                if let subvalue = Double(PT2.strippedtext) {
                    let Symbol = self.Price2.replacingOccurrences(of: self.YearVuTxt.text!.strippedtext, with: "")
                    self.YearVuSubTxt.text = String(format: "\(Symbol)%.2f/ month",(subvalue/12))
                } else{
                    self.YearVuSubTxt.text = ""
                }
            } else {
                self.YearVuSubTxt.text = ""
            }
             
            
//            
//            if let PT3 = UserDefaults.standard.string(forKey: "PriceTag3") {
//                if let subvalue = Double(PT3.strippedtext) {
//                    let Symbol = self.Price3.replacingOccurrences(of: self.Three_MonthTxt.text!.strippedtext, with: "")
//                    self.Three_MonthSubTxt.text = String(format: "\(Symbol)%.2f/ month",(subvalue/3))
//                } else{
//                    self.Three_MonthSubTxt.text = ""
//                }
//            } else {
//                self.Three_MonthSubTxt.text = ""
//            }
        
            
            
            
            if let PT1 = UserDefaults.standard.string(forKey: "PriceTag1") {
                if let subvalue = Double(PT1.strippedtext) {
                    let Symbol = self.Price1.replacingOccurrences(of: self.Six_MonthVuTxt.text!.strippedtext, with: "")
                    self.Six_MonthVuSubTxt.text = String(format: "\(Symbol)%.2f/ Day",(subvalue/30))
                } else{
                    self.Six_MonthVuSubTxt.text = ""
                }
            } else {
                self.Six_MonthVuSubTxt.text = ""
            }
        }
    }
    
    
    func setupLabel() {
        
        let str = "After the 3-day free trial, this subscription auto-renews at the end of each plan and will be charged to your Apple ID account unless cancelled 24 hours in advance. You may manage your subscriptions and turn off the auto-renewal by going to your Account Settings. No cancellation of the current subscription is allowed during the active subscription period. Please note that refunds are not available for any unused portion of the subscription period. Additionally, if you start a subscription during a free trial, any remaining trial time will be forfeited. By subscribing, you agree to our Terms of Use and Privacy Policy."
         let attributedString = NSMutableAttributedString(string: str)
        var foundRange = attributedString.mutableString.range(of: "Terms of Use")

        attributedString.addAttribute(NSAttributedString.Key.link, value: TermsURL, range: foundRange)
        foundRange = attributedString.mutableString.range(of: "Privacy Policy")
        attributedString.addAttribute(NSAttributedString.Key.link, value: PrivacyURL, range: foundRange)
        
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
    
    

    
    
    
    @IBAction func Back(_ sender: Any) {
        navigationController?.popViewController(animated: true)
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
    
    

    @IBAction func TermsAndCondition(_ sender: Any) {
        UIApplication.shared.open(URL(string: TermsURL)!)
    }
    
    
    @IBAction func Privacy(_ sender: Any) {
        UIApplication.shared.open(URL(string: PrivacyURL)!)
    }
    
    
    
    override func viewDidDisappear(_ animated: Bool) {
        App_Protocol.delegatePlayer?.MaximisePlayer()
    }
    
    
    
    
    func Reset() {
        self.Three_MonthVu.roundCorner(corner: 7)
        self.Six_MonthVu.roundCorner(corner: 7)
        self.YearVu.roundCorner(corner: 7)
        
        
        self.Three_MonthSubTxt.isHidden = true
        self.Six_MonthVuSubTxt.isHidden = true
        self.YearVuSubTxt.isHidden = true
    }
    
    
    
    
    @IBAction func PaymentSelection(_ sender: UIButton) {
        self.Reset()
        switch  sender.tag {
        case 0:
            self.Six_MonthVu.roundCorner(Selected: true, corner: 7,color: PrimaryColor)
            self.Six_MonthVuSubTxt.isHidden = false
        case 1:
            self.YearVu.roundCorner(Selected: true, corner: 7,color: PrimaryColor)
            self.YearVuSubTxt.isHidden = false
        case 2:
            self.Three_MonthVu.roundCorner(Selected: true, corner: 7,color: PrimaryColor)
            self.Three_MonthSubTxt.isHidden = false
        default:
            break
        }
        
        self.productSelected = sender.tag
    }
    

    @IBAction func Continue_Action(_ sender: UIButton) {
        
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
            self.OneYear()
        case 2:
            self.threemonth()
        default:
            self.sixmonth()
        }
    }

    

}



// MARK: pay Config

extension SubscriptionViewController {
    
    
    func sixmonth(_ enable:Bool = false) {
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            PRODUCT_ID = self.PriductIDArray[0]
            self.LoaderVu.Load(sourceL: self)
              if iapProducts.count > 0 {
                    purchaseProduct(product: iapProducts[0])
              } else {
                  self.checkNetworkStatus()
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
            PRODUCT_ID = self.PriductIDArray[1]
            self.LoaderVu.Load(sourceL: self)
              if iapProducts1.count > 0 {
                    purchaseProduct(product: iapProducts1[0])
              } else {
                  self.checkNetworkStatus()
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
              }
        } else {
            DispatchQueue.main.async {
                self.view.makeToast("No internet connection", duration: 2.0, position: .bottom)
            }
        }
        
    }
    
    
    
    
    
    
    func threemonth(_ enable:Bool = false) {
        if NetworkManager.sharedInstance.isConnectedToInternet() {
            PRODUCT_ID = self.PriductIDArray[2]
            self.LoaderVu.Load(sourceL: self)
              if iapProducts2.count > 0 {
                    purchaseProduct(product: iapProducts2[0])
              } else {
                  self.checkNetworkStatus()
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
              }
        } else {
            self.view.makeToast("No internet connection", duration: 2.0, position: .bottom)
        }
    }
    
    
    
    func checkNetworkStatus() {
        if IS_SUBSCRIPTION_ENABLE == 1 {
            self.Callapi(i:0)
        }
    }
    
    
    
    
    
    
    
    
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
                            self.navigationController?.popViewController(animated: true)
                        }
                    }
                    
                case .failed:
                    SKPaymentQueue.default().finishTransaction(transaction as! SKPaymentTransaction)
                    dismiss(animated: false, completion: nil)
                    self.LoaderComplete(LoaderMsg: "Something went wrong", LoaderImg: "error")
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+1.5) {
                        self.dismiss(animated: false, completion: nil)
                        self.LoaderVu.close()
                    }
                         
                case .restored:
                    self.LoaderComplete(LoaderMsg: "Restore Success", LoaderImg: "error")
                    SKPaymentQueue.default().finishTransaction(transaction as! SKPaymentTransaction)
                    dismiss(animated: false, completion: nil)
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
            
            
            for item in response.products {
                let purchasingProduct = item as SKProduct
                print("item.price : ",purchasingProduct.price)
                
                let numberFormatter = NumberFormatter()
                numberFormatter.formatterBehavior = .behavior10_4
                numberFormatter.numberStyle = .currency
                numberFormatter.locale = purchasingProduct.priceLocale
                
                
                
            }
            
            
            
            
        if response.products.count > 0 {

            let purchasingProduct = response.products[0] as SKProduct
            self.Product_title.append(purchasingProduct.localizedTitle)
                        
            let numberFormatter = NumberFormatter()
            numberFormatter.formatterBehavior = .behavior10_4
            numberFormatter.numberStyle = .currency
            numberFormatter.locale = purchasingProduct.priceLocale
            
            
            if purchasingProduct.localizedTitle == self.PriductIDArray[0] {
                self.iapProducts = response.products
                self.Price1 = numberFormatter.string(from: purchasingProduct.price)!
                self.Six_MonthVuTxt.text = self.Price1
                self.sixMonthIndicator.isHidden = true
                
            } else if purchasingProduct.localizedTitle == self.PriductIDArray[1] {
                self.iapProducts1 = response.products
                self.Price2 = numberFormatter.string(from: purchasingProduct.price)!
                self.YearVuTxt.text = self.Price2
                self.OneYearIndicator.isHidden = true
                
            } else if purchasingProduct.localizedTitle == self.PriductIDArray[2] {
                self.iapProducts2 = response.products
                self.Price3 = numberFormatter.string(from: purchasingProduct.price)!
                self.Three_MonthTxt.text = self.Price3
                self.threeMonthIndicator.isHidden = true
                
            }
            
            
            self.checkTrialEligibility(for: purchasingProduct)
            
            
//            if self.Product_title.count == 1 {
//                
//                if self.Price1 == "" {
//                    self.iapProducts = response.products
//                    self.Price1 = numberFormatter.string(from: purchasingProduct.price)!
//                    self.Six_MonthVuTxt.text = self.Price1
//                    self.sixMonthIndicator.isHidden = true
//                    UserDefaults.standard.setValue(self.Price1, forKey: "PriceTag1")
//                    
//                } else {
//                    UserDefaults.standard.setValue(numberFormatter.string(from: purchasingProduct.price)!, forKey: "PriceTag1")
//                    self.iapProducts = response.products
//                    self.sixMonthIndicator.isHidden = true
//                }
//            }
            
            
//            if self.Product_title.count == 2 {
//                if self.Price2 == "" {
//                    self.iapProducts1 = response.products
//                    self.Price2 = numberFormatter.string(from: purchasingProduct.price)!
//                    self.YearVuTxt.text = self.Price2
//                    self.OneYearIndicator.isHidden = true
//                    
//                    UserDefaults.standard.setValue(self.Price2, forKey: "PriceTag2")
//                    
//                } else {
//                    
//                    UserDefaults.standard.setValue(numberFormatter.string(from: purchasingProduct.price)!, forKey: "PriceTag2")
//                    self.iapProducts1 = response.products
//                    self.OneYearIndicator.isHidden = true
//                }
//
//            }
            
            
            
//            if self.Product_title.count == 3 {
//                
//                if self.Price3 == "" {
//                    self.iapProducts2 = response.products
//                    self.Price3 = numberFormatter.string(from: purchasingProduct.price)!
//                    self.Three_MonthTxt.text = self.Price3
//                    self.threeMonthIndicator.isHidden = true
//                    
//                    UserDefaults.standard.setValue(self.Price3, forKey: "PriceTag3")
//                    
//                } else {
//                    UserDefaults.standard.setValue(numberFormatter.string(from: purchasingProduct.price)!, forKey: "PriceTag3")
//                    self.iapProducts2 = response.products
//                    self.threeMonthIndicator.isHidden = true
//                }
//                
//                self.SavingsLbl.isHidden = false
//                self.Offer.isHidden = false
//                
//              }
            }
        }

        DispatchQueue.main.async {
            self.SubValue_Action()
        }
        
            
    }
    
    
    
    
    
    
    func checkTrialEligibility(for product: SKProduct) {
        if let discount = product.introductoryPrice {
            print("Free trial available for \(discount.subscriptionPeriod.unit.rawValue) \(discount.subscriptionPeriod.numberOfUnits)")
        } else {
        }
    }
    
    
    
    func Callapi(i:Int) {
        if i <= 2 {
            self.callingApi(i:i)
        }
    }
    
    
    
    func callingApi(i:Int) {
        self.PRODUCT_ID = self.PriductIDArray[i]
        self.fetchAvailableProducts()
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()+0.2) {
            self.Callapi(i: i+1)
        }
    }
    
    
    // MARK: - Fetch all available IAP products which is created in iTunes connect.
    
    func fetchAvailableProducts() {
        let productIdentifiers = NSSet(objects: PRODUCT_ID)
        
        guard let identifier = productIdentifiers as? Set<String> else { return }
        productsRequest = SKProductsRequest(productIdentifiers: identifier)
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





// MARK: Loader

extension SubscriptionViewController {
    
    
    func Loader(LoaderMsg:String) {
        let alert = UIAlertController(title: nil, message: LoaderMsg, preferredStyle: .alert)
        let loadingIndicator = UIActivityIndicatorView(frame: CGRect(x: 10, y: 5, width: 50, height: 50))
        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.style = UIActivityIndicatorView.Style.gray
        loadingIndicator.startAnimating();
        alert.view.addSubview(loadingIndicator)
        self.present(alert, animated: true, completion: nil)
    }
    
    
    
    func LoaderComplete(LoaderMsg:String,LoaderImg:String) {
        let alert = UIAlertController(title: nil, message: LoaderMsg, preferredStyle: .alert)
        let loaderImage = UIImageView(frame: CGRect(x: 15, y: 20, width: 20, height: 20))
        loaderImage.image = UIImage(named: LoaderImg)
        alert.view.addSubview(loaderImage)
        self.present(alert, animated: true, completion: nil)
    }
    
}
