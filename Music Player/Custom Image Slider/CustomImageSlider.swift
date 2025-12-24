//
//  CustomImageSlider.swift
//  Music Player
//
//  Created by ajayprasanth on 16/05/24.
//

import SwiftUI








// =>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>
// =>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>



struct ImageSlider: View {
    
    private let images = ["slide1", "slide2", "slide3", "slide4", "slide5", "slide6"]
    private let TitleList = ["Welcome to\nMusic app", "Vibrant Music Player", "MP3 Cutter", "Theme Selection", "Sleep-timer", "Speed"]
    
    private let ContentList = ["Step into a world where every beat finds its perfect echo. Welcome to your ultimate musical journey.", "Sync your soul with the soundwaves. Let our Vibrant Music Player amplify your auditory experience.", "Carve your adored sound. Explore new dimensions of music with MP3 Cutter's precision tools.", "Craft your style, express your vibe. Dive into an array of captivating options with Theme Selection.", "Ease into bedtime bliss with your favorite tunes. Sleep-timer ensures a relaxing and restful night.", "From slow jams to high-speed beats, customize your tempo. Let every track resonate with your momentum."]
    
    var body: some View {
        TabView {
//            ForEach(images, id: \.self) { item in
            ForEach(0..<images.count, id: \.self) { index in
                VStack {
                    Image(images[index])
                       .resizable()
                       .frame(width: ScreenWidth-20, height: ScreenWidth-20)
                       .padding(20)
                   Text(TitleList[index])
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                        .font(.system(size: 32))
                        .minimumScaleFactor(0.01)
                        .frame(maxWidth: ScreenWidth, alignment: .leading)
                        .padding(20)
                    Text(ContentList[index])
                         .foregroundColor(.white)
                         .frame(maxWidth: ScreenWidth-40, alignment: .leading)
                   Spacer()
                }
                .frame(maxWidth: ScreenWidth, maxHeight: ScreenHeight)
            }
        }
        .tabViewStyle(PageTabViewStyle())
        .background(.black)
    }
}

struct ImageSlider_Previews: PreviewProvider {
    static var previews: some View {
        ImageSlider()
    }
}


// =>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>
// =>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>=>
