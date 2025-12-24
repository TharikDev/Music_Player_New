//
//  CoreDataModel.swift
//  Music Player
//
//  Created by ajayprasanth on 06/11/23.
//



import UIKit
import CoreData

@available(iOS 13.0, *)
class CoreDataModel: NSObject {
        
    
    @NSManaged public var color_id: String?
    @NSManaged public var note: String?
    
    var VerseList:Array<String>  = []
    var DateList:Array<Date>  = []
    
    
    var VerseInfo:Array<String>  = []
    var FolderList:Array<String>  = []
    var VerseTitleList:Array<String>  = []
    var MP3_AudioStatus:Array<String>  = []
    var verseStrings:String = ""
    var BasePath:String = ""
    var BasePathtype:String = "2"
    var copyright_name:String = ""
    var copyright_url:String = ""
    var PayDate:String = ""
    var GetallappInfo:String = ""
     
    var CardAry:Array<String> = []
    
    static let sharedInstance = CoreDataModel()
     
    
    
    func deleteAllData(entity: String, PlistName:String, completion:@escaping (_ results:Bool, _ error:Error?) -> ()) {
        
        guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
        let managedContext = appdelegate.persistentContainer.viewContext
        let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
        let request = NSFetchRequest<NSFetchRequestResult>()
           request.entity = userEntity
    
        let predicate = NSPredicate(format: "listName = %@", PlistName)
            request.predicate = predicate

        do
        {
            let results = try managedContext.fetch(request)
                for managedObject in results
                {
                    let managedObjectData:NSManagedObject = managedObject as! NSManagedObject
                    managedContext.delete(managedObjectData)
                }
            
            DeletePlist(entity: CDPlaylist, PlistName: PlistName)
             
                try! managedContext.save()

            completion(true, nil)
        } catch let error as NSError {
            print("Detele all data in \(entity) error : \(error) \(error.userInfo)")
            completion(true, nil)
        }

    }
    
    
    
    
    func deleteFavItem(entity: String, songUrl:String) {
        
        guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
        let managedContext = appdelegate.persistentContainer.viewContext
        let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
        let request = NSFetchRequest<NSFetchRequestResult>()
           request.entity = userEntity
    
        let predicate = NSPredicate(format: "songUrl = %@", songUrl)
            request.predicate = predicate

        do
        {
            let results = try managedContext.fetch(request)
                for managedObject in results
                {
                    let managedObjectData:NSManagedObject = managedObject as! NSManagedObject
                    managedContext.delete(managedObjectData)
                }
             
                try! managedContext.save()

        } catch let error as NSError {
            print("Detele all data in \(entity) error : \(error) \(error.userInfo)")
        }

    }
    
    
    
    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    
    
    
    
    
    func deleteURLItem(entity: String, URLitem:String) {
        
        guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
        let managedContext = appdelegate.persistentContainer.viewContext
        let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
        
        let request = NSFetchRequest<NSFetchRequestResult>()
           request.entity = userEntity
    
        let predicate = NSPredicate(format: "songUrl = %@", URLitem)
            request.predicate = predicate

        do
        {
            let results = try managedContext.fetch(request)
                for managedObject in results
                {
                    let managedObjectData:NSManagedObject = managedObject as! NSManagedObject
                    managedContext.delete(managedObjectData)
                }
            
                try! managedContext.save()

        } catch let error as NSError {
            print("Detele all data in \(entity) error : \(error) \(error.userInfo)")
        }
        
        
    }
    
    
    
    //    MARK: - Insert end-date
          func coreDataInsertEndDate(_ entity:String,endDate:String) {
                guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
                let managedContext = appdelegate.persistentContainer.viewContext
                let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
                let request = NSFetchRequest<NSFetchRequestResult>()
                   request.entity = userEntity
                let predicate = NSPredicate(format: "endDate = %@", endDate)
               request.predicate = predicate
            do
            {
                let results =
                       try managedContext.fetch(request)
                if results.count != 0 {
                   let objectUpdate = results[0] as! NSManagedObject
                       objectUpdate.setValue(endDate, forKey: "endDate")
                 }
                else {
                    let user = NSManagedObject(entity: userEntity!, insertInto: managedContext)
                        user.setValue(endDate, forKey: "endDate")
                }
                do {
                    try managedContext.save()
                } catch let error  as NSError {
                    print("Could not save: \(error),\(error.userInfo)")
                   }
                }
            catch
            {
                print(error)
            }


           }
    
    
    
    

    
    
    
//    func deleteURLItem(entity: String, URLitem:String, completion:@escaping (_ results:Bool, _ error:Error?) -> ()) {
//        
//        guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
//        let managedContext = appdelegate.persistentContainer.viewContext
//        let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
//        
//        let request = NSFetchRequest<NSFetchRequestResult>()
//           request.entity = userEntity
//    
//        let predicate = NSPredicate(format: "songUrl = %@", URLitem)
//            request.predicate = predicate
//
//        do
//        {
//            let results = try managedContext.fetch(request)
//                for managedObject in results
//                {
//                    let managedObjectData:NSManagedObject = managedObject as! NSManagedObject
//                    managedContext.delete(managedObjectData)
//                }
//            
//                try! managedContext.save()
//
//            completion(true, nil)
//        } catch let error as NSError {
//            print("Detele all data in \(entity) error : \(error) \(error.userInfo)")
//        }
//        
//        
//    }
    
    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    
    
    func DeletePlist(entity:String, PlistName:String) {
        guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
        let managedContext = appdelegate.persistentContainer.viewContext
        let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
        let request = NSFetchRequest<NSFetchRequestResult>()
           request.entity = userEntity
    
        let predicate = NSPredicate(format: "name = %@", PlistName)
            request.predicate = predicate

        do
        {
            let results = try managedContext.fetch(request)
                for managedObject in results
                {
                    let managedObjectData:NSManagedObject = managedObject as! NSManagedObject
                    managedContext.delete(managedObjectData)
                }
             
                try! managedContext.save()
        } catch let error as NSError {
            print("Detele all data in \(entity) error : \(error) \(error.userInfo)")
        }
    }
    
    
    

    
    func AllPlayListItems2(entity:String, PlistName:String) -> [AllPlayList] {
        var PlayLists  = [AllPlayList]()
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
        
                let predicate = NSPredicate(format: "listName = %@", PlistName)
                    request.predicate = predicate
                        do {
                            PlayLists = try context.fetch(request) as! [AllPlayList]
                    } catch let err as NSError {
                        print(err.debugDescription)
                    }
            return PlayLists
          }
    
    
    
    
    
    
    
    
    func deleteAllData(_ entity:String) {
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
            let managedContext = appDelegate.persistentContainer.viewContext
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
            fetchRequest.returnsObjectsAsFaults = false
            do
            {
                let results = try managedContext.fetch(fetchRequest)
                for managedObject in results
                {

                    let managedObjectData:NSManagedObject = managedObject as! NSManagedObject
                    managedContext.delete(managedObjectData)
                }
            } catch let error as NSError {
                print("Detele all data in \(entity) error : \(error) \(error.userInfo)")
            }
    }
    
    
 
    func AllPlayListItems(entity:String, PlistName:String) -> [AllPlayList] {
        var PlayLists  = [AllPlayList]()
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
        
                let predicate = NSPredicate(format: "listName = %@", PlistName)
                    request.predicate = predicate
                        do {
                            PlayLists = try context.fetch(request) as! [AllPlayList]
                    } catch let err as NSError {
                        print(err.debugDescription)
                    }
            return PlayLists
          }
    
    
    
    
    func AllPlayListName(entity:String) -> [PlaylistName] {
        var PlayLists  = [PlaylistName]()
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
                        do {
                            PlayLists = try context.fetch(request) as! [PlaylistName]
                    } catch let err as NSError {
                        print(err.debugDescription)
                    }
            return PlayLists
          }
    
    
    
    
    
    
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    // MARK: - Insert and Delete Play List Songs
    
    func InsertPlayListSongs(_ entity:String,listName:String, songUrl:String) {
            guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
            let managedContext = appdelegate.persistentContainer.viewContext
            let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
            let request = NSFetchRequest<NSFetchRequestResult>()
               request.entity = userEntity
        
             request.predicate = NSPredicate(format: "songUrl = %@ AND listName = %@", songUrl, listName)
        
            do
                {
                    let results =
                           try managedContext.fetch(request)
                    if results.count == 0 {
                        let user = NSManagedObject(entity: userEntity!, insertInto: managedContext) as! AllPlayList
                        user.listName = listName
                        user.songUrl = songUrl
                    }
                    
            do {
                try managedContext.save()
            } catch let error  as NSError {
                print("Could not save: \(error),\(error.userInfo)")
               }
            }
        catch
        {
            print(error)
        }
        
       }
    
    
    
    
    func CheckInsertPlayListSongs(_ entity:String,listName:String, songUrl:String, completion:@escaping (_ results:Bool) -> ()) {
        
        var isAlreadyAdded:Bool = false
        
            guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
            let managedContext = appdelegate.persistentContainer.viewContext
            let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
            let request = NSFetchRequest<NSFetchRequestResult>()
               request.entity = userEntity
        
             request.predicate = NSPredicate(format: "songUrl = %@ AND listName = %@", songUrl, listName)
        
            do
                {
                    let results =
                           try managedContext.fetch(request)
                    if results.count == 0 {
                        let user = NSManagedObject(entity: userEntity!, insertInto: managedContext) as! AllPlayList
                        user.listName = listName
                        user.songUrl = songUrl
                    } else {
                        isAlreadyAdded = true
                    }
                    
            do {
                try managedContext.save()
                completion(isAlreadyAdded)
            } catch let error  as NSError {
                print("Could not save: \(error),\(error.userInfo)")
               }
            }
        catch
        {
            print(error)
        }
        
       }
    
    
    
    

    
    func RenamePlayList(_ entity:String,listName:String,Rename:String, completion:@escaping (_ results:Bool) -> ()) {
            guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
            let managedContext = appdelegate.persistentContainer.viewContext
            let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
            let request = NSFetchRequest<NSFetchRequestResult>()
               request.entity = userEntity
        
        
        DispatchQueue.main.async {
            request.predicate = NSPredicate(format: "listName = %@",listName)
           do
               {
                   let results =
                          try managedContext.fetch(request)
                   
                   if results.count != 0 {
                       for managedObject in results
                       {
                           let objectUpdate:NSManagedObject = managedObject as! NSManagedObject
                                objectUpdate.setValue(Rename, forKey: "listName")
                       }
                    }
           
           do {
               try managedContext.save()
               completion(true)
           } catch let error  as NSError {
               print("Could not save: \(error),\(error.userInfo)")
              }
           }
       catch
       {
           print(error)
       }
     }
        
}
    
    
    
    
    
    
    
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
    func DeletePlayListSongs(_ entity:String,listName:String, songUrl:String) {
            guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
            let managedContext = appdelegate.persistentContainer.viewContext
            let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
            let request = NSFetchRequest<NSFetchRequestResult>()
               request.entity = userEntity
        
             request.predicate = NSPredicate(format: "songUrl = %@ AND listName = %@", songUrl, listName)
        
            do
            {
                let results = try managedContext.fetch(request)
                    for managedObject in results
                    {
                        let managedObjectData:NSManagedObject = managedObject as! NSManagedObject
                        managedContext.delete(managedObjectData)
                    }
             
                    try! managedContext.save()
            } catch let error as NSError {
                print("Detele all data in \(entity) error : \(error) \(error.userInfo)")
            }
       }
    
    
    
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
        
    
    
    //MARK: - Insert Speech Settings
    func InsertPlayList(_ entity:String,PlayList:String,SongList:Int = 0) {
            guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
            let managedContext = appdelegate.persistentContainer.viewContext
            let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
            let request = NSFetchRequest<NSFetchRequestResult>()
               request.entity = userEntity
        
            let predicate = NSPredicate(format: "name = %@", PlayList)
                request.predicate = predicate
        
            do
                {
                    let results =
                           try managedContext.fetch(request)
                    if results.count != 0 {
                       let objectUpdate = results[0] as! NSManagedObject
                            objectUpdate.setValue(PlayList, forKey: "name")
                            objectUpdate.setValue(SongList, forKey: "songs")
                     }
                    else {
                        let user = NSManagedObject(entity: userEntity!, insertInto: managedContext)
                            user.setValue(PlayList, forKey: "name")
                    }
                    
            do {
                try managedContext.save()
            } catch let error  as NSError {
                print("Could not save: \(error),\(error.userInfo)")
               }
            }
        catch
        {
            print(error)
        }
                
       }
    
    
    
    
    
    
    func SongList(entity:String,listName:String) -> [String] {
        var AllSongList:[String] = []
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
                    let predicate = NSPredicate(format: "listName = %@", listName)
                    request.predicate = predicate
                 
                        do {
                            let result = try context.fetch(request)
                            for data in result as! [NSManagedObject] {
//                                AllSongList.append((data.value(forKey: "songUrl") as! URL))
                                AllSongList.append(data.value(forKey: "songUrl") as? String ?? "")
                                
                            }
                            
                    } catch let err as NSError {
                        print(err.debugDescription)
                    }
        
            return AllSongList
          }
    
    
    
    func FavSongList(entity:String) -> [String] {
        var AllSongList:[String] = []
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
                 
                        do {
                            let result = try context.fetch(request)
                            
                            for data in result as! [NSManagedObject] {
                                AllSongList.append(data.value(forKey: "songUrl") as? String ?? "")
                            }
                            
                    } catch let err as NSError {
                        print(err.debugDescription)
                    }
        
            return AllSongList
          }
    
    
    //MARK: - Insert Speech Settings
    func InsertFavSongs(_ entity:String, songUrl:String) {
            guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
            let managedContext = appdelegate.persistentContainer.viewContext
            let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
            let request = NSFetchRequest<NSFetchRequestResult>()
               request.entity = userEntity
        
            let predicate = NSPredicate(format: "songUrl = %@", songUrl)
                request.predicate = predicate
            do
                {
                    let results =
                           try managedContext.fetch(request)
                    if results.count == 0 {
                        let user = NSManagedObject(entity: userEntity!, insertInto: managedContext)
                            user.setValue(songUrl, forKey: "songUrl")
                     }
            do {
                try managedContext.save()
            } catch let error  as NSError {
                print("Could not save: \(error),\(error.userInfo)")
               }
            }
        catch
        {
            print(error)
        }
        
       }
    
    
    
    
    
    
    
    func SongSCount(entity:String,listName:String) -> [String] {
//        var AllSongList:Int = 0
        var AllSongList:[String] = []
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
                    let predicate = NSPredicate(format: "listName = %@", listName)
                    request.predicate = predicate
                 
                        do {
                            let result = try context.fetch(request)
                            
                            for data in result as! [NSManagedObject] {
                                AllSongList.append(data.value(forKey: "songUrl") as? String ?? "")
                            }
                                                        
//                            AllSongList = result.count
                            
                    } catch let err as NSError {
                        print(err.debugDescription)
                    }
        
            return AllSongList
          }
    
    
 
    
  //=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>
  //=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>
    
    func AllSongSCount(entity:String) -> [String] {
//        var AllSongList:Int = 0
        var AllSongList:[String] = []
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
                 
                        do {
                            let result = try context.fetch(request)
                            
                            for data in result as! [NSManagedObject] {
                                
                                AllSongList.append("\(data.value(forKey: "listName") as? String ?? "") => \(data.value(forKey: "songUrl") as? String ?? "")")
                            }
                                                        
//                            AllSongList = result.count
                            
                    } catch let err as NSError {
                        print(err.debugDescription)
                    }
        
            return AllSongList
          }
    
    //=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>
    //=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>
    
    
    
    //MARK: - Get More Book Share
    func GetAppImageSave(entity:String) -> Array<String> {
          self.VerseInfo.removeAll()
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
                        do {
                            let result = try context.fetch(request)
                            
                            print("result :",result)
                            
                            for data in result as! [NSManagedObject] {
                                let MarkStatus = String(format: "%i####%@####%@####%@####%@####%@",(data.value(forKey: "appId") as? Int16 ?? ""), (data.value(forKey: "appName") as? String ?? ""), (data.value(forKey: "apptype") as? String ?? ""), (data.value(forKey: "appurl") as? String ?? ""), (data.value(forKey: "developed_by") as? String ?? ""), (data.value(forKey: "thumburl") as? String ?? ""))
                                
                                self.VerseInfo.append(MarkStatus)
                             }
                        }
                    catch let err as NSError {
                        print(err.debugDescription)
                    }
            return  self.VerseInfo
          }
    
    
    
    
    func GetAppImageName(entity:String) -> Array<String> {
          self.VerseInfo.removeAll()
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
                        do {
                            let result = try context.fetch(request)
                            
                            print("result :",result)
                            
                            for data in result as! [NSManagedObject] {
                                let MarkStatus = (data.value(forKey: "appName") as? String ?? "")
                                self.VerseInfo.append(MarkStatus)
                             }
                        }
                    catch let err as NSError {
                        print(err.debugDescription)
                    }
            return  self.VerseInfo
          }
    
    
    
    
    
    
    //MARK: - More Book Share
    

    func MoreAppApi(_ entity:String, appdelegate: AppDelegate, managedContext: NSManagedObjectContext, appId:Int16, appName:String, apptype:String, appurl:String, developed_by:String, thumburl:String) {
          
            let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
          
        do
        {
                let user = NSManagedObject(entity: userEntity!, insertInto: managedContext)
                    user.setValue(appId, forKey: "appId")
                    user.setValue(appName, forKey: "appName")
                    user.setValue(apptype, forKey: "apptype")
                    user.setValue(appurl, forKey: "appurl")
                    user.setValue(developed_by, forKey: "developed_by")
                    user.setValue(thumburl, forKey: "thumburl")
            do {
                try managedContext.save()
            } catch let error  as NSError {
                print("Could not save: \(error),\(error.userInfo)")
               }
            }
        catch
        {
            print(error)
        }
        
       }
    

    
    
    // get enddate
    func GetEndDate(entity:String) -> String {
          self.VerseInfo.removeAll()
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
                        do {
                            let result = try context.fetch(request)
                            for data in result as! [NSManagedObject] {
                                self.PayDate = String(format: "%@",(data.value(forKey: "endDate") as? String ?? "")) //
                        }
                    } catch let err as NSError {
                        print(err.debugDescription)
                    }
            return  self.PayDate
          }
    
    
    
    
    func saveValidityDate(_ entity:String, Enddate:String, TransactionId:String, StartDate:String, product_id:String)  {
        guard let appdelegate = UIApplication.shared.delegate as? AppDelegate else {return}
        let managedContext = appdelegate.persistentContainer.viewContext
        let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
        let user = NSManagedObject(entity: userEntity!, insertInto: managedContext)
                       
        print("Enddate :",Enddate)
        
                user.setValue(Enddate, forKey: "endDate")
                user.setValue(TransactionId, forKey: "transactionId")
                user.setValue(StartDate, forKey: "startDate")
                user.setValue(product_id, forKey: "productId")
    
                do {
                    try managedContext.save()
            } catch let error  as NSError {
                    print("Could not save: \(error),\(error.userInfo)")
        }
    }
    
    
    
    
    func GetValidituInfo(entity:String) -> String {
          self.VerseInfo.removeAll()
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
                        do {
                            let result = try context.fetch(request)
                            for data in result as! [NSManagedObject] {
                                self.PayDate = String(format: "%@/%@/%@/%@",(data.value(forKey: "endDate") as? String ?? ""), (data.value(forKey: "productId") as? String ?? ""), (data.value(forKey: "transactionId") as? String ?? ""), (data.value(forKey: "startDate") as? String ?? "")) //
                        }
                            
                            
                    } catch let err as NSError {
                        print(err.debugDescription)
                    }
            return  self.PayDate
          }
    
    
    
    
    func GetMoreBookShare(entity:String) -> Array<String> {
        
          self.VerseInfo.removeAll()
                let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
                    request.returnsObjectsAsFaults = false
                        do {
                            let result = try context.fetch(request)
                            
                            for data in result as! [NSManagedObject] {
                                let MarkStatus = String(format: "%@####%i####%i####%@####%@####%@####%@", (data.value(forKey: "bookThumbURL") as? String ?? ""),(data.value(forKey: "book_age") as? Int16 ?? ""), (data.value(forKey: "book_id") as? Int16 ?? ""), (data.value(forKey: "book_name") as? String ?? ""), (data.value(forKey: "book_published_by") as? String ?? ""), (data.value(forKey: "book_url") as? String ?? ""), (data.value(forKey: "storeTitle") as? String ?? ""))
                                
                                self.VerseInfo.append(MarkStatus)
                             }
                        }
                    catch let err as NSError {
                        print(err.debugDescription)
                    }
            return  self.VerseInfo
          }
    
    
    
    
    //MARK: - More Book Share

      func MoreBookShare(_ entity:String, appdelegate: AppDelegate, managedContext: NSManagedObjectContext, bookThumbURL:String, book_age:Int16, book_description:String, book_id:Int16, book_name:String, book_published_by:String, book_url:String, storeTitle:String) {
          
            
            let userEntity = NSEntityDescription.entity(forEntityName: entity, in: managedContext)
          
        do
        {
            
                let user = NSManagedObject(entity: userEntity!, insertInto: managedContext)
                    user.setValue(bookThumbURL, forKey: "bookThumbURL")
                    user.setValue(book_age, forKey: "book_age")
                    user.setValue(book_description, forKey: "book_description")
                    user.setValue(book_id, forKey: "book_id")
                    user.setValue(book_name, forKey: "book_name")
                    user.setValue(book_published_by, forKey: "book_published_by")
                    user.setValue(book_url, forKey: "book_url")
                    user.setValue(storeTitle, forKey: "storeTitle")
            
            do {
                try managedContext.save()
            } catch let error  as NSError {
                print("Could not save: \(error),\(error.userInfo)")
               }
            }
        catch
        {
            print(error)
        }
        
       }
    
    
}


