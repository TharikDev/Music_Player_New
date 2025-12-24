//
//  Extension_File.swift
//  Music Player
//
//  Created by ajayprasanth on 02/11/23.
//

import UIKit
import StoreKit
import AVFoundation
import Photos

class Extension_File: NSObject {

}


extension UIView {
    private static let lineDashPattern: [NSNumber] = [6, 6]
    private static let lineDashWidth: CGFloat = 1.3

    func addDashedBorderView() {
        self.backgroundColor! = UIColor.white.withAlphaComponent(0.3)
        let path = CGMutablePath()
        let shapeLayer = CAShapeLayer()
        shapeLayer.lineWidth = UIView.lineDashWidth
        shapeLayer.strokeColor = UIColor.white.cgColor
        shapeLayer.lineDashPattern = UIView.lineDashPattern
        path.addLines(between: [CGPoint(x: bounds.width , y: 0 ),
                                CGPoint(x: bounds.width, y: bounds.maxY )])
        
        path.addLines(between: [CGPoint(x: 0 , y: 0 ),
                                CGPoint(x: 0, y:  bounds.height)])
        
        shapeLayer.path = path
        layer.addSublayer(shapeLayer)
    }
}


extension UIView {
    private static let DashPattern: [NSNumber] = [5, 7]
    private static let DashWidth: CGFloat = 1.0

    func addDashedLine() {
        self.backgroundColor! = UIColor.clear
        let path = CGMutablePath()
        let shapeLayer = CAShapeLayer()
        shapeLayer.lineWidth = UIView.DashWidth
        shapeLayer.strokeColor = UIColor.lightGray.cgColor
        shapeLayer.lineDashPattern = UIView.DashPattern
        path.addLines(between: [CGPoint(x: bounds.minX, y: bounds.height/2),
                                CGPoint(x: bounds.maxX, y: bounds.height/2)])
        shapeLayer.path = path
        layer.addSublayer(shapeLayer)
    }
}




// view blue frame
  extension UIButton {
      func borderStyle(Color:UIColor, radius:CGFloat) {
        self.layer.masksToBounds = true
        self.layer.cornerRadius = radius
        self.layer.borderColor = Color.cgColor
        self.layer.borderWidth = 1
    }
}



extension UIView {
    func AbotyUsBorderVu() {
        self.layer.cornerRadius = 6
        self.layer.masksToBounds = false
        self.layer.borderColor = UserDefaults.standard.color(forKey: "AppThemeColor")?.cgColor
        self.layer.borderWidth = 1
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
extension UISwitch {
    func switchStyle() {
        self.onTintColor = PrimaryColor
        self.layer.cornerRadius = self.frame.height/2
        self.layer.masksToBounds = true
        self.layer.backgroundColor = UIColor.systemGray3.cgColor
    }
}
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


extension UIView {
    func ViewShadow(_ round:CGFloat, color: UIColor) {
        self.layer.cornerRadius = round
        self.layer.shadowColor = color.cgColor
        self.layer.shadowOpacity = 0.5
        self.layer.shadowOffset = CGSize.zero
        self.layer.shadowRadius = 5
    }
}




extension UIView {
    func MusicViewShadow(_ round:CGFloat, color: UIColor) {
        self.layer.cornerRadius = round
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOffset = CGSize(width: 3, height: 3)
        self.layer.shadowOpacity = 0.3
        self.layer.shadowRadius = 3.0
        
    }
}


extension UIView {
    func RoundVu() {
        self.layer.cornerRadius = self.layer.frame.height/2
        self.layer.masksToBounds = true
    }
}


extension UILabel {
    func RoundLbl() {
        self.layer.cornerRadius = self.layer.frame.height/2
        self.layer.masksToBounds = true
    }
}




extension UIView {
    func BorderButton(borderColor:UIColor,ButtonColor:UIColor) {
        self.layer.cornerRadius = 6
        self.layer.borderColor = borderColor.cgColor
        self.layer.borderWidth = 1.0
        self.layer.backgroundColor = ButtonColor.cgColor
        self.layer.masksToBounds = true
    }
}







extension UIView {
    func roundCorner(Selected:Bool = false, corner:CGFloat, color:UIColor = .gray) {
        self.layer.masksToBounds = true
        self.layer.cornerRadius = corner
        self.layer.borderWidth = Selected ? 2:1
        self.layer.borderColor = color.cgColor
    }
}






extension UIView {
    func SideShadow() {
        self.layer.masksToBounds = false
        self.layer.shadowColor = UIColor.lightGray.cgColor
        self.layer.shadowOpacity = 0.8
        self.layer.shadowOffset = CGSize(width: 3, height: 3)
        self.layer.shadowRadius = 2
    }
}



extension UIView {
    func ViewBorder(color:UIColor, radius:CGFloat = 4) {
        self.layer.borderColor = color.cgColor
        self.layer.borderWidth = 1
        self.layer.cornerRadius = radius
    }
}

extension UILabel {
    func LabelBorder(color:UIColor, radius:CGFloat = 4) {
        self.layer.borderColor = color.cgColor
        self.layer.borderWidth = 1
        self.layer.cornerRadius = radius
    }
}


extension UIImageView {
    func ImageBorder(color:UIColor, radius:CGFloat = 4) {
        self.layer.borderColor = color.cgColor
        self.layer.borderWidth = 1
        self.layer.cornerRadius = radius
    }
}



// MARK: ZOOM VIEW

extension UIView {
    func zoomIn(duration: TimeInterval = 0.2) {
        self.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        UIView.animate(withDuration: duration, delay: 0.0, options: [.curveLinear], animations: { () -> Void in
            self.transform = .identity
            }) { (animationCompleted: Bool) -> Void in
        }
    }
}




extension String {

    func fromBase64() -> String? {
        guard let data = Data(base64Encoded: self) else {
            return nil
        }

        return String(data: data, encoding: .utf8)
    }

    func toBase64() -> String {
        return Data(self.utf8).base64EncodedString()
    }

}





extension String {
    func withoutHtmlTags() -> String {
        let str = self.replacingOccurrences(of: "<style>[^>]+</style>", with: "", options: .regularExpression, range: nil)
        return str.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
    }
}



extension String {
    func deletingPrefix(_ prefix: String) -> String {
        guard self.hasPrefix(prefix) else { return self }
        return String(self.dropFirst(prefix.count))
    }
}




// Radius

extension UIView {
   func roundCorners(corners: UIRectCorner, radius: CGFloat) {
        let path = UIBezierPath(roundedRect: bounds, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        layer.mask = mask
    }
}



// MARK: - Color Extension

extension UserDefaults {

    func color(forKey key: String) -> UIColor? {

        guard let colorData = data(forKey: key) else { return nil }

        do {
            return try NSKeyedUnarchiver.unarchivedObject(ofClass: UIColor.self, from: colorData)
        } catch let error {
            print("color error \(error.localizedDescription)")
            return nil
        }

    }

    func set(_ value: UIColor?, forKey key: String) {

        guard let color = value else { return }
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: color, requiringSecureCoding: false)
            set(data, forKey: key)
        } catch let error {
            print("error color key data not saved \(error.localizedDescription)")
        }

    }
    
}


extension UIColor {
    func toHexString() -> String {
        var r:CGFloat = 0
        var g:CGFloat = 0
        var b:CGFloat = 0
        var a:CGFloat = 0

        getRed(&r, green: &g, blue: &b, alpha: &a)

        let rgb:Int = (Int)(r*255)<<16 | (Int)(g*255)<<8 | (Int)(b*255)<<0

        return NSString(format:"#%06x", rgb) as String
    }

    convenience init(red: Int, green: Int, blue: Int) {
        assert(red >= 0 && red <= 255, "Invalid red component")
        assert(green >= 0 && green <= 255, "Invalid green component")
        assert(blue >= 0 && blue <= 255, "Invalid blue component")

        self.init(red: CGFloat(red) / 255.0, green: CGFloat(green) / 255.0, blue: CGFloat(blue) / 255.0, alpha: 1.0)
    }

}



extension String {
       func lines() -> CGFloat {

        var fontsize =  UserDefaults.standard.integer(forKey: "FontSize")
        if fontsize == 0 { fontsize = 17 }
        
        let font =  UIFont(name: UserDefaults.standard.string(forKey: "FontStyle")!, size: CGFloat(fontsize)*(1.2))
       let width = ScreenWidth-40
           let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font: font as Any], context: nil)

        return boundingBox.height/font!.lineHeight
       }
}



extension String {
    
       func Notelines() -> CGFloat {

       let font =  UIFont(name: UserDefaults.standard.string(forKey: "FontStyle")!, size: 14)
       let width = ScreenWidth-20
       let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font: font as Any], context: nil)

        return boundingBox.height/font!.lineHeight
       }
}



// set nib in uiview
extension UIView {
    class func fromNib(named: String? = nil) -> Self {
        let name = named ?? "\(Self.self)"
        guard
            let nib = Bundle.main.loadNibNamed(name, owner: nil, options: nil)
            else { fatalError("missing expected nib named: \(name)") }
        guard
            let view = nib.first as? Self
            else { fatalError("view of type \(Self.self) not found in \(nib)") }
        return view
    }
}

extension UIView {
    func chapterLayout(color:UIColor) {
      self.layer.masksToBounds = true
      self.layer.cornerRadius = 10
        self.layer.borderColor = color.cgColor
      self.layer.borderWidth = 1
  }
}


// MARK:  Date Format convert
extension Date {
    func string(format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter.string(from: self)
    }
}


extension Date {

    func interval(ofComponent comp: Calendar.Component, fromDate date: Date) -> Int {

        let currentCalendar = Calendar.current

        guard let start = currentCalendar.ordinality(of: comp, in: .era, for: date) else { return 0 }
        guard let end = currentCalendar.ordinality(of: comp, in: .era, for: self) else { return 0 }

        return end - start
    }
}






extension UIView {

    func asImage() -> UIImage {
            let renderer = UIGraphicsImageRenderer(bounds: bounds)
        return renderer.image { rendererContext in
            layer.render(in: rendererContext.cgContext)
        }
    }
}


extension Date {
    
    static var threeMonth: Date { return Date().threemonthAfter }
    static var sixMonth: Date { return Date().sixmonthAfter }
    static var oneYear: Date { return Date().oneYearAfter }
    static var yesterday: Date { return Date().dayBefore }
    static var tomorrow:  Date { return Date().dayAfter }
    static var Week:  Date { return Date().twoWeek }
    static var oneMonth:  Date { return Date().twoWeek }
    static var popupDate:  Date { return Date().popupDay }
    static var current:  Date { return Date() }
    
    
    
    var threemonthAfter: Date {
        return Calendar.current.date(byAdding: .month, value: 3, to: noon)!
    }
    
    var sixmonthAfter: Date {
        return Calendar.current.date(byAdding: .month, value: 6, to: noon)!
    }
    
    var oneYearAfter: Date {
        return Calendar.current.date(byAdding: .year, value: 1, to: noon)!
    }
    
    
    var popupDay: Date {
        return Calendar.current.date(byAdding: .day, value: 1, to: noon)!
    }
    
    
    var dayBefore: Date {
        return Calendar.current.date(byAdding: .day, value: -10, to: noon)!
    }
    
    var twoWeek: Date {
        return Calendar.current.date(byAdding: .day, value: 14, to: noon)!
    }
    
    var oneMonth: Date {
        return Calendar.current.date(byAdding: .day, value: 30, to: noon)!
    }
    
    var dayAfter: Date {
        return Calendar.current.date(byAdding: .day, value: 2, to: noon)!
    }
    var noon: Date {
        return Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: self)!
    }
    var month: Int {
        return Calendar.current.component(.month,  from: self)
    }
    var isLastDayOfMonth: Bool {
        return dayAfter.month != month
    }
}



extension Date {
    
  func isEqualTo(_ date: Date) -> Bool {
    return self == date
  }
  func isGreaterThan(_ date: Date) -> Bool {
     return self > date
  }
  func isSmallerThan(_ date: Date) -> Bool {
     return self < date
  }
}





// MARK: Cleat Temp Files

extension FileManager {
    func clearTmpDirectory() {
        do {
            let tmpDirectory = try contentsOfDirectory(atPath: NSTemporaryDirectory())
            try tmpDirectory.forEach {[unowned self] file in
                let path = String.init(format: "%@%@", NSTemporaryDirectory(), file)
                try self.removeItem(atPath: path)
            }
        } catch {
            print(error)
        }
    }
}



extension String {

    var stripped: String {
        let okayChars = Set("abcdefghijklmnopqrstuvwxyz ABCDEFGHIJKLKMNOPQRSTUVWXYZ1234567890")
        return self.filter {okayChars.contains($0) }
    }
}


extension String {

    var strippedtext: String {
        let okayChars = Set(".abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLKMNOPQRSTUVWXYZ1234567890")
        return self.filter {okayChars.contains($0) }
    }
}





 extension UILabel {

    func addInterlineSpacing(spacingValue: CGFloat = 2) {

        guard let textString = text else { return }
        
        let attributedString = NSMutableAttributedString(string: textString)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = spacingValue

        attributedString.addAttribute(
            .paragraphStyle,
            value: paragraphStyle,
            range: NSRange(location: 0, length: attributedString.length
        ))

        attributedText = attributedString
    }

}



extension UINavigationController {
  func popToViewController(ofClass: AnyClass, animated: Bool = true) {
    if let vc = viewControllers.last(where: { $0.isKind(of: ofClass) }) {
      popToViewController(vc, animated: animated)
    }
  }
}




extension UILabel {
    var maxNumberOfLinesHome: Int {
        let maxSize = CGSize(width: frame.size.width, height: CGFloat(MAXFLOAT))
        let text = (self.text ?? "") as NSString
        let textHeight = text.boundingRect(with: maxSize, options: .usesLineFragmentOrigin, attributes: [.font: font as Any], context: nil).height
        let lineHeight = font.lineHeight
        return Int(ceil(textHeight + lineHeight + lineHeight))
    }
}



extension SKStoreReviewController {
    public static func requestReviewInCurrentScene() {
        if let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
            DispatchQueue.main.async {
                requestReview(in: scene)
            }
        }
    }
}


extension UIImage {
  convenience init?(url: URL?) {
    guard let url = url else { return nil }
            
    do {
      self.init(data: try Data(contentsOf: url))
    } catch {
      print("Cannot load image from url: \(url) with error: \(error)")
      return nil
    }
  }
}




extension DispatchQueue {

    static func background(delay: Double = 0.0, background: (()->Void)? = nil, completion: (() -> Void)? = nil) {
        DispatchQueue.global(qos: .background).async {
            background?()
            if let completion = completion {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: {
                    completion()
                })
            }
        }
    }

}



extension AVPlayer {
   func stop() {
    self.seek(to: CMTime.zero)
    self.pause()
   }
}


extension UIImageView {
    func downloaded(from url: URL, contentMode mode: ContentMode = .scaleAspectFill) {
        contentMode = mode
        self.image = UIImage(named: "placeholderFull")
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard
                let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200,
                let mimeType = response?.mimeType, mimeType.hasPrefix("image"),
                let data = data, error == nil,
                let image = UIImage(data: data)
                else { return }
            DispatchQueue.main.async() { [weak self] in
                self?.image = image
            }
        }.resume()
    }
    func downloaded(from link: String, contentMode mode: ContentMode = .scaleAspectFill) {
        guard let url = URL(string: link) else { return }
        downloaded(from: url, contentMode: mode)
    }
}




extension String {
    public func imageFromUrl() -> UIImage {
        let imageURL = NSURL(string: self)
        let imagedData = NSData(contentsOf: imageURL! as URL)!
         return UIImage(data: imagedData as Data)!
    }
}


//
//extension String {
//    func Download()  {
//        let url = NSURL(string: "http://live-wallpaper.net/iphone/img/app/i/p/iphone-4s-wallpapers-mobile-backgrounds-dark_2466f886de3472ef1fa968033f1da3e1_raw_1087fae1932cec8837695934b7eb1250_raw.jpg");
//        var err: NSError?
//        var imageData :NSData = NSData.dataWithContentsOfURL(url,options: NSDataReadingOptions.DataReadingMappedIfSafe, error: &err)
//        var bgImage = UIImage(data:imageData)
//    }
//}
//
//


extension UIImage {

    func imageWithSize(scaledToSize newSize: CGSize) -> UIImage {

        UIGraphicsBeginImageContextWithOptions(newSize, false, 0.0)
        self.draw(in: CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height))
        let newImage: UIImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return newImage
    }

}



// MARK: - Save in gallery
extension UIImage {
    func writeToPhotoAlbum() {
        let newImagePNG = self.pngData()
        let saveableImage = UIImage(data: newImagePNG!)
        UIImageWriteToSavedPhotosAlbum(saveableImage!, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    
    @objc func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            // we got back an error!
           
        } else {
            print("Sucess")
        }
    }
}




extension UIImage {
    
    func photoPermission(SourceVc:UIViewController) {
        let photos = PHPhotoLibrary.authorizationStatus()
        DispatchQueue.main.async {
            switch photos {
            case .notDetermined:
                PHPhotoLibrary.requestAuthorization({status in
                    if status == .authorized{
                        DispatchQueue.main.async {
                            self.writeToPhotoAlbum()
                            SourceVc.view.makeToast("Image saved in gallery", duration: 2.0, position: .center)
                        }
                    } else {
                        DispatchQueue.main.async {
                            SourceVc.view.makeToast("Image not saved in gallery", duration: 2.0, position: .center)
                        }
                    }
                })
            case .authorized:
                self.writeToPhotoAlbum()
                SourceVc.view.makeToast("Image saved in gallery", duration: 2.0, position: .center)
            case .denied:
                SourceVc.view.makeToast("Image not saved in gallery", duration: 2.0, position: .center)
            default:
               break
            }
        }
    }
    
}




extension String {
        func BackgroundImgUrl() -> String {
            let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
            let BGpath = paths + "/\(self)"
            return BGpath
        }
}


extension UIImage {

    func saveToDocuments(filename:String) {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documentsDirectory.appendingPathComponent(filename)
        if let data = self.jpegData(compressionQuality: 1.0) {
            do {
                try data.write(to: fileURL)
            } catch {
                print("error saving file to documents:", error)
            }
        }
    }
    
    
    func saveToDocumentsAdPNG(filename:String) {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documentsDirectory.appendingPathComponent(filename)
        if let data = self.pngData() {
            do {
                try data.write(to: fileURL)
            } catch {
                print("error saving file to documents:", error)
            }
        }
    }

}


extension UIView{
    func rotate() {
        let rotation : CABasicAnimation = CABasicAnimation(keyPath: "transform.rotation.z")
        rotation.toValue = NSNumber(value: M_PI * 2)
        rotation.duration = 3
        rotation.isCumulative = true
        rotation.repeatCount = FLT_MAX
        self.layer.add(rotation, forKey: "rotationAnimation")
    }
}




extension UIImage {
    static func animatedGif(named: String, framesPerSecond: Double = 10) -> UIImage? {
        guard let asset = NSDataAsset(name: named) else { return nil }
        return animatedGif(from: asset.data, framesPerSecond: framesPerSecond)
    }

    static func animatedGif(from data: Data, framesPerSecond: Double = 10) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let imageCount = CGImageSourceGetCount(source)
        var images: [UIImage] = []
        for i in 0 ..< imageCount {
            if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
                images.append(UIImage(cgImage: cgImage))
            }
        }
        return UIImage.animatedImage(with: images, duration: Double(images.count) / framesPerSecond)
    }
}



extension AVPlayer {
    
    func urlOfCurrentlyPlayingInPlayer() -> URL? {
        return ((self.currentItem?.asset) as? AVURLAsset)?.url
    }
     
}


extension URL {
    func ValidateUrl() -> String {
        var Path:String = ""
        
        if self.path.contains("/Documents") {
            Path = self.path.components(separatedBy: "/Documents")[1]
        } else {
            Path = self.valueOf("id")!
        }
        
        return Path
    }
}
