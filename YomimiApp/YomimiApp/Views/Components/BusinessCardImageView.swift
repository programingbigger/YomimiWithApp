//
//  BusinessCardImageView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/11/23.
//

import SwiftUI

struct BusinessCardImageView: View {
    
    let imageURLs: [String?]
    let titlelist: [String]
    
    var body: some View {
        
        #if DEBUG
        let _ = print("【BusinessCard ==ImageView== 】確認\(titlelist)")
//        let _ = print("【BusinessCard ==ImageView== 】確認\(imageURLs.count)")
//        let _ = print("【BusinessCard ==ImageView== 】確認\(imageURLs.map{$0})")
        #endif
        
        VStack {
            
            
            Grid {
                ForEach(0..<2) { row in
                    GridRow {
                        ForEach(0..<5) { col in
                            if row == 0 {
                                #if DEBUG
                                let _ = print("⭐️⭐️⭐️【BusinessCard ==ImageView== 】imageURLがあるか？の確認\(imageURLs[col])")
                                #endif
                                BookCoverView(title: titlelist[col], thumbnailURL: imageURLs[col])
                            } else {
                                BookCoverView(title: titlelist[4+col+1], thumbnailURL: imageURLs[4+col+1])
                            }
                                                        
                        }
                    }
                }
            }
            
            
        }
    }
}

//private struct BusinessCardImage:View {
//    var body: some View {
//        /*@START_MENU_TOKEN@*//*@PLACEHOLDER=Hello, world!@*/Text("Hello, world!")/*@END_MENU_TOKEN@*/
//    }
//}

#Preview {
    BusinessCardImageView(imageURLs: [], titlelist: [])
}
