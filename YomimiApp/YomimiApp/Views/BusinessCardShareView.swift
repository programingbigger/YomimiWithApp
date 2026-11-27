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
    @State private var cover: UIImage?
    private var selectedBooks: [BookRecord] {
        SelectedBookIDs.compactMap { id in books.first { $0.id == id}  }
    }
    
    var body: some View {
        
        #if DEBUG
        let _ = print("【BusinessCardShareView】確認\(selectedBooks.count)")
        let _ = print("【BusinessCardShareView】確認\(selectedBooks.map{ $0.thumbnailURL })") // [OptionalのURL文字列] が返ってっくる
        #endif
        
        NavigationStack {
            VStack {
                
                // 名刺代わりの10冊
                if let cover {
                    Image(uiImage: cover)
                        .resizable()
                        .scaledToFit()
                        .padding(12)
                        .frame(height: 200)
                        .background(RoundedRectangle(cornerRadius: 20).fill(.appSurface))
                        .padding(16)
                } else {
                    Text("名刺を作っています・・・")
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
                        
                        // タグ付け部分のタイトル
                        Text("ハッシュタグ（いくつでも）")
                        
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
            // 非同期処理で名刺画像を取得
            .task {
                let urllist: [String?] = selectedBooks.map{ $0.thumbnailURL }
                let titlelist: [String] = selectedBooks.map{ $0.title }
                cover = await businessCardManager.makeCardImage(imageURLlist: urllist, titlelist: titlelist)
            }
        }
        .navigationTitle("シェア")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    BusinessCardShareView(SelectedBookIDs:[])
}

// 予備（名刺代わりの10冊 + アンダーライン）
//VStack(spacing: 6) {
//    Text("名刺代わりの10冊")
//    Capsule()
//        .fill(Color.accentMid)
//        .frame(width: 36, height: 2)
//}
