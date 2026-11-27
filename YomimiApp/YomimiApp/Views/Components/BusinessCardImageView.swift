//
//  BusinessCardImageView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/11/23.
//

import SwiftUI

struct BusinessCardImageView: View {
    
    let covers: [UIImage?]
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
                            let index = row*5+col
                            BusinessCardCover(uiImage: covers[index], title: titlelist[index])
                        }
                    }
                }
            }
        }
    }
}

// 名刺代わりの一冊における、1冊分の書影を表示する。もし画像がない場合は、CoverPlaceholderを使用
private struct BusinessCardCover:View {
    
    let uiImage: UIImage?
    let title: String
    
    var body: some View {
        if let uii = uiImage {
            Image(uiImage: uii)
                .resizable()
                .scaledToFit()
                .aspectRatio(2/3, contentMode: .fit)
                .clipped()
        } else {
            CoverPlaceholder(title: title)
                .aspectRatio(2/3, contentMode: .fit)
        }
        
    }
}

// URLが取得できなかった時ようの表紙View
private struct CoverPlaceholder:View {
    
    let title: String
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6).fill(Color(.appSurface))
            RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.3))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(4)
                .padding(8)
            }
        }
}


#Preview {
    BusinessCardImageView(covers: [], titlelist: [])
}
