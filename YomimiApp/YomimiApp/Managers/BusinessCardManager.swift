//
//  BusinessCardManager.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/11/23.
//

import Foundation
import SwiftUI

@MainActor
class BusinessCardManager {
    
    // 非同期型 URLから画像を取得
    private func downloadCover(urlString: String?) async -> UIImage? {
        
        #if DEBUG
        print("【BusinessCard ==Manager== downloadCover】非同期のダウンロード処理 開始")
        #endif
        
        guard let s = urlString
            , let url = URL(string: s) else { return nil }
        guard let (data, _) = try? await URLSession.shared.data(from: url) else { return nil } // エラーはnilで返却される
        return UIImage(data: data)
    }
    
    // 書影の画像を取得する
    func makeCardImage(imageURLlist: [String?], titlelist: [String]) async -> UIImage? {
        #if DEBUG
        print("【BusinessCard ==Manager== getUIImage】書影View > 画像を取得する処理 開始")
        #endif
        var covers: [UIImage?] = []
        for url in imageURLlist {
            covers.append(await downloadCover(urlString: url))
        }
        let renderer = ImageRenderer(content: BusinessCardImageView(covers: covers, titlelist: titlelist))
        return renderer.uiImage
    }
}
