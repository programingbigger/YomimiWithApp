//
//  BusinessCardShareView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/11/23.
//

import SwiftUI
import SwiftData

struct BusinessCardShareView: View {
    
    let SelectedBookIDs: [UUID]
    var businessCardManager = BusinessCardManager()
    @Query private var books: [BookRecord]
    private var selectedBooks: [BookRecord] {
        SelectedBookIDs.compactMap { id in books.first { $0.id == id}  }
    }
    
    var body: some View {
        
        #if DEBUG
        let _ = print("【BusinessCardShareView】確認\(selectedBooks.count)")
        let _ = print("【BusinessCardShareView】確認\(selectedBooks.map{ $0.thumbnailURL })") // [OptionalのURL文字列] が返ってっくる
        #endif
        
        VStack {
            // プレビュー部分
            ZStack {
                // 下地
                RoundedRectangle(cornerRadius: 20)
                    .fill(.appSurface)
                    .frame(height: 200)
                    .shadow(color: .black.opacity(0.08), radius: 8, y:2)
                    .padding(16)
                
                let urls: [String?] = selectedBooks.map{ $0.thumbnailURL }
                let titles: [String] = selectedBooks.map{ $0.title }
                
                if let image = businessCardManager.getUIImage(imageURLs: urls, titles: titles) {
                    
                    // 書影の描画
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()

                } else {
                    Text("画像変換に失敗・・・")
                }
            }
            
            // タグ付け
            ZStack {
                // 下地
                RoundedRectangle(cornerRadius: 20)
                    .fill(.appSurface)
                    .frame(height: 200)
                    .shadow(color: .black.opacity(0.08), radius: 8, y:2)
                    .padding(16)
                
                // タグ一覧
                VStack(alignment: .leading) {
                    Capsule().frame(width:150, height:30)
                    Capsule().frame(width:150, height:30)
                    Capsule().frame(width:150, height:30)
                    Capsule().frame(width:150, height:30)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 32)
            }
            
            // シェアボタン
            Button {
                
            } label: {
                Text("シェアする")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color(.black))
                    .cornerRadius(12)
                    .padding(.horizontal, 18)
            }
        }
        .frame(maxWidth: .infinity,  maxHeight: .infinity)
        .background(Color("AppBackground"))
    }
}

#Preview {
    BusinessCardShareView(SelectedBookIDs:[])
}
