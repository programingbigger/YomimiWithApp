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
                .resizable()
        }
        .task {
            while !Task.isCancelled {
                
                do {
                    try await Task.sleep(for: .milliseconds(500))
                    imgcnt = (imgcnt%6==0 ? 1 : imgcnt+1)
                } catch {
                    break
                }
                
                #if DEBUG
                print("【SplashView】起動中")
                #endif
            }
        }
    }
}

#Preview {
    SplashView()
}
