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
        VStack(alignment: .center) {
            Image("splash_\(imgcnt)")
                .resizable()
                .scaledToFit()
            Text("Yomimi")
                .foregroundStyle(Color(.splashTitle))
                .font(.custom("Baskerville-BoldItalic", size: 55))
                .tracking(1.5)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.splash))
        .task {
            while !Task.isCancelled {
                do {
                    if imgcnt == 6 {
                        try await Task.sleep(for: .milliseconds(800))
                    } else {
                        try await Task.sleep(for: .milliseconds(400))
                    }
                    imgcnt = (imgcnt%6==0 ? 6 : imgcnt+1) // 一旦ちょうどで終わるように・・・
                } catch {
                    break
                }
            }
        }
    }
}

#Preview {
    SplashView()
}
