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
    func getUIImage(imageURLs: [String?], titles: [String]) -> UIImage? {
        let renderer = ImageRenderer(content: BusinessCardImageView(imageURLs: imageURLs, titlelist: titles))
        #if DEBUG
        print("【BusinessCard ==Manager== 】型を確認\(type(of: renderer.uiImage))")
        print("【BusinessCard ==Manager== 】タイトルの取得を確認を確認\(titles.count))")
        #endif
        return renderer.uiImage
    }
}
