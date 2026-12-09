//
//  SplashView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/09.
//

import SwiftUI

struct SplashView: View {
    
    @State private var imgcnt: Int = 1
    
    var body: some View {
        ZStack {
            Image("splash_\(imgcnt)")
                .frame(width: 300, height: 300)
        }
        .task {
            while imgcnt < 7 { // 一旦4枚目で終わる感じにする
                try? await Task.sleep(for: .milliseconds(500))
                imgcnt = (imgcnt%6==0 ? 1 : imgcnt+1)
            }
        }
    }
}

#Preview {
    SplashView()
}
