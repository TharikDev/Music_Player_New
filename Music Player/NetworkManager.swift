//
//  NetworkManager.swift
//  Music Player
//
//  Created by ajayprasanth on 06/11/23.
//


import UIKit
import Alamofire
import Foundation
//import SwiftyJSON
 
@available(iOS 13.0, *)
class NetworkManager: NSObject {
    static let sharedInstance = NetworkManager() 
    
    var receiptString:String = ""
    
    
    //MARK:- internet connection check
    func isConnectedToInternet() -> Bool {
        return NetworkReachabilityManager()!.isReachable
    }

    
    
    //MARK:- post api call method
   func requestPOSTGETData(urlString:String, params:Dictionary<String, AnyObject>, completion:@escaping (_ resultDictionary:Dictionary<String,AnyObject>?, _ error:Error?) -> ()) {
       
       let headers = [
                   "Content-Type": "application/x-www-form-urlencoded"
               ]
       
       let param = self.convertParams(toString: params)
       let postData = NSMutableData(data: param!.data(using: String.Encoding.utf8)!)
           let request = NSMutableURLRequest(url: NSURL(string: urlString)! as URL,
                                             cachePolicy: .useProtocolCachePolicy,
                                             timeoutInterval: 60.0)
           request.httpMethod = "POST"
           request.allHTTPHeaderFields = headers
           request.httpBody = postData as Data

           let session = URLSession.shared
           let dataTask = session.dataTask(with: request as URLRequest, completionHandler: { (data, response, error) -> Void in
               
               if (error != nil) {
                   print(error!)
               } else {
                   let httpResponse = response as? HTTPURLResponse
                   print(httpResponse!)

                   do {
                       let json = try JSONSerialization.jsonObject(with: data!, options: .allowFragments)
                       completion((json as! Dictionary<String, AnyObject>), nil)
                       
                   } catch {
                       print(error)
                   }

               }
           })

           dataTask.resume()
       
        
       }
    
    
    
    func convertParams(toString parameters: Dictionary<String, AnyObject>) -> String? {
    
        let cookieHeader = (parameters.compactMap({ (key, value) -> String in
            return "\(key)=\(value)"
        }) as Array).joined(separator: "&")
        
        
       return cookieHeader
    }
    
    


    //MARK: - post api call method
   func requestPOSTTestData(urlString:String, params:Dictionary<String, AnyObject>, completion:@escaping (_ resultDictionary:Dictionary<String,AnyObject>?, _ error:Error?) -> ()) {

    let headers = [
                "Content-Type": "application/x-www-form-urlencoded"
            ]
     
       
       let fileUrl = URL(fileURLWithPath: urlString)
       
       
    let param = self.convertParams(toString: params)
    let postData = NSMutableData(data: param!.data(using: String.Encoding.utf8)!)
        let request = NSMutableURLRequest(url: fileUrl as URL,
                                          cachePolicy: .useProtocolCachePolicy,
                                          timeoutInterval: 60.0)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = headers
        request.httpBody = postData as Data

        let session = URLSession.shared
        let dataTask = session.dataTask(with: request as URLRequest, completionHandler: { (data, response, error) -> Void in
            if (error != nil) {
                print(error!)
            } else {
                let httpResponse = response as? HTTPURLResponse
                print(httpResponse!)
            
                do {
                    let json = try JSONSerialization.jsonObject(with: data!, options: .allowFragments)
                     
                    completion((json as! Dictionary<String, AnyObject>), nil)
                    
                } catch {
       print(error)
                }

            }
        })

        dataTask.resume()
    
     
    }
    
    
    
    
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    
    
    
    
    //MARK: - Call Image Id
    
   func requestPOSTImageData(urlString:String, params:Dictionary<String, AnyObject>, completion:@escaping (_ resultDictionary:Dictionary<String,AnyObject>?, _ error:Error?) -> ()) {

    let headers = [
                "Content-Type": "application/x-www-form-urlencoded"
            ]
     
       let fileUrl = URL(fileURLWithPath: urlString)
       
    let param = self.convertParams(toString: params)
    let postData = NSMutableData(data: param!.data(using: String.Encoding.utf8)!)
        let request = NSMutableURLRequest(url: fileUrl as URL,
                                          cachePolicy: .useProtocolCachePolicy,
                                          timeoutInterval: 60.0)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = headers
        request.httpBody = postData as Data

        let session = URLSession.shared
        let dataTask = session.dataTask(with: request as URLRequest, completionHandler: { (data, response, error) -> Void in
            if (error != nil) {
                print(error?.localizedDescription)
            } else {
                let httpResponse = response as? HTTPURLResponse
                print(httpResponse!)
            
                do {
                    let json = try JSONSerialization.jsonObject(with: data!, options: .allowFragments)
                     
                    completion((json as! Dictionary<String, AnyObject>), nil)
                    
                } catch {
                        print(error)
                }
            }
        })

        dataTask.resume()
    }
    
    
    
    
    
    
    
    //MARK: - Post Subscription Receipt Data
    
   func SubscriptionGetReceipt(urlString:String, params:Dictionary<String, AnyObject>, completion:@escaping (_ resultDictionary:Dictionary<String,AnyObject>?, _ error:Error?) -> ()) {
   
       let param = self.convertParams(toString: params)
       let postData = NSMutableData(data: param!.data(using: String.Encoding.utf8)!)
       
       let headers = [
                   "Content-Type": "application/x-www-form-urlencoded"
               ]
       
          guard let serviceUrl = URL(string: urlString) else { return }
          var request = URLRequest(url: serviceUrl)
          request.httpMethod = "POST"
         request.allHTTPHeaderFields = headers
          request.httpBody = postData as Data
          
          let session = URLSession.shared
          session.dataTask(with: request) { (data, response, error) in
              if error != nil {
                  print("error :",error?.localizedDescription)
              }
              if let response = response {
                  print(response)
              }
              if let data = data {
                  do {
                      let json = try JSONSerialization.jsonObject(with: data, options: [])
                      completion((json as! Dictionary<String, AnyObject>), nil)
                  } catch {
                      print(error)
                  }
              }
          }.resume()
    }
   
    
    
    func SubscriptionInsertReceipt(urlString:String, params:Dictionary<String, AnyObject>, completion:@escaping (_ resultDictionary:Dictionary<String,AnyObject>?, _ error:Error?) -> ()) {
        
        
        let param = self.convertParams(toString: params)
        let postData = NSMutableData(data: param!.data(using: String.Encoding.utf8)!)
        
        let headers = [
                    "Content-Type": "application/x-www-form-urlencoded"
                ]
        
           guard let serviceUrl = URL(string: urlString) else { return }
           var request = URLRequest(url: serviceUrl)
           request.httpMethod = "POST"
          request.allHTTPHeaderFields = headers
           request.httpBody = postData as Data
           
           let session = URLSession.shared
           session.dataTask(with: request) { (data, response, error) in
               if error != nil {
                   print("error :",error?.localizedDescription)
               }
               if let response = response {
                   print(response)
               }
               if let data = data {
                   do {
                       let json = try JSONSerialization.jsonObject(with: data, options: [])
                       completion((json as! Dictionary<String, AnyObject>), nil)
                   } catch {
                       print(error)
                   }
               }
           }.resume()
     }
    
    
    
    
    
    func GetPay_History(url: String,completion:@escaping (_ resultDictionary:Dictionary<String,AnyObject>?, _ error:Error?) -> ()) {
        
        
        let recept = GetReceptKey.shared.ReceptId()
        let urlComponent = URLComponents(string: url)!
        let parameters = ["password":SHARED_SECRET,
                          "receipt-data": recept ] as [String : AnyObject]


            let headers = [ "Content-Type": "application/json"]
            var request = URLRequest(url: urlComponent.url!)
            request.httpMethod = "POST"
            request.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
            request.allHTTPHeaderFields = headers

                      AF.request(request).responseJSON { response in

                          switch response.result {
                          case .success:

                              if let JSON = response.value as? Dictionary<String,AnyObject>{
                                completion(JSON, nil)
                              }
                              else {
                                  completion(nil, response.error! as Error)
                              }
                          case .failure(let error):
                              completion(nil, response.error! as Error)
                          }
                      }
           }
    
    
    
}

    
