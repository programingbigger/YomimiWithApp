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
    let hashTags:[String] = ["#名刺代わりの10冊", "#名刺代わりの小説10冊", "#本好きな人と繋がりたい", "#読書好きと繋がりたい", "#読書垢", "#読書垢と繋がりたい", "#読了"] // 一旦ハードコーディング。ここでしか使わないから
    let defaultHashTag: String = "#Yomimi"
    @State private var shareHashTagList:[String] = []
    @Query private var books: [BookRecord]
    @State private var cover: UIImage?
    private var selectedBooks: [BookRecord] {
        SelectedBookIDs.compactMap { id in books.first { $0.id == id}  }
    }
    private var sendHashTags: String {
        shareHashTagList.joined(separator: " ") + " " + defaultHashTag
    }
    
    var body: some View {
        
        NavigationStack {
            
            ScrollView {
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
                            .frame(height: 300)
                            .shadow(color: .black.opacity(0.08), radius: 8, y:2)
                            .padding(16)
                        
                        // タグ一覧
                        VStack(alignment: .leading) {
                            
                            // タグ付け部分のタイトル
                            Text("ハッシュタグ（いくつでも）")
                            
                            // ハッシュタグボタン
                            ForEach(hashTags, id: \.self) { tag in
                                HashTagRegistedButton(
                                    tag: tag
                                    , hasHashTag: shareHashTagList.contains(tag)
                                    , onSelectedTags: {
                                        shareHashTagList.contains(tag) ? shareHashTagList.removeAll { $0 == tag } : shareHashTagList.append(tag)
                                    }
                                )
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 32)
                        
                        #if DEBUG
                        let _ = print("【BusinessCardShareView】リスト数：\(shareHashTagList.count)")
                        let _ = shareHashTagList.forEach {
                            print("【BusinessCardShareView】登録された内容: \($0)")
                        }
                        #endif
                        
                    }
                    .padding(.vertical, 16)
                    
                    // シェアボタン
                    if let cover {
                        let shareImage = Image(uiImage: cover)
                        ShareLink(
                            item: shareImage
                            , message: Text(sendHashTags)
                            , preview: SharePreview("名刺代わりの10冊", image: shareImage)
                        ) {
                            shareButtonLabel // シェアボタンの見た目
                        }
                    } else {
                        shareButtonLabel
                            .opacity(0.4)
                    }
                }
            }
            .padding(.bottom, 20) // 本タブのための余白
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
    
    // シェアボタンの見た目
    private var shareButtonLabel: some View {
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

// 登録するハッシュタグ一覧
private struct HashTagRegistedButton: View {
    
    let tag: String
    let hasHashTag: Bool
    let onSelectedTags: () -> Void
    
    var body: some View {
        Button() {
            onSelectedTags()
        } label: {
            Text(tag)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .background(hasHashTag ? Color.accentColor : Color.tabInactive)
                .cornerRadius(12)
        }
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
