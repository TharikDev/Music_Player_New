//
//  PreviewImage.swift
//  Music Player
//
//  Created by ajayprasanth on 29/10/24.
//

import SwiftUI
import Combine

struct PreviewImage: View {
    
    @Binding var imageWidth : CGFloat
    @Binding var imageHeight:CGFloat
    @Binding var imageData:Data
    
    
    var body: some View {
            Image(uiImage: UIImage(named: "MovilePreview")!)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: imageWidth, height: imageHeight)
                    .overlay(
                        
                        ZStack{
                            Image(uiImage: UIImage(data: imageData)!)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .mask(
                                        Image(uiImage: UIImage(named: "MovilePreview")!)
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .background(.clear)
                                            .frame(width: imageWidth, height: imageHeight)
                                    )
                        }
                    )
                    .background(.black)
    }
}



