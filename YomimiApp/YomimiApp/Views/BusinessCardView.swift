//
//  BusinessCardView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/04/06.
//　S-06〜08　名刺（プレビュー・選択・シェア）

/*
 # 役割
 「名刺代わりの本10選」を作る画面（S-06〜08 名刺）
 ・10個の枠と「名刺代わりの本を選ぼう」ボタンを表示する
 ・枠やボタンを押すと、本を選ぶシート（SelectBookView）を開く
 
 # 位置
 【フロント側】現在は見た目とシートの開閉のみ（データの取得・保存はしていない）
 
 Views/HomeView（名刺タブ）⇨ Views/⭐️ ⇨ Views/SelectBookView
 
 # 補足
 選択数（SelectCount）は押した回数を数えているだけで、実際に選んだ本とはまだ連動していない
 */

import SwiftUI
import SwiftData

struct BusinessCardView: View {
    
    @State var isShowingSelectBookView: Bool = false // 本を選択画面遷移フラグ
    @State var isBusinessCardShareView: Bool = false // Xへシェア画面遷移フラグ
    @State var SelectedBookIDs: [UUID] = [] // 選んだ本を格納するリスト
    @Query private var books: [BookRecord]
    
    var body: some View {
        
        NavigationStack {
            
            Divider()
            
            Spacer()
            
            ZStack {
                
                //白い背景下地の作成
                RoundedRectangle(cornerRadius: 20)
                    .fill(.appSurface)
                    .shadow(color: .black.opacity(0.08), radius: 8, y:2)
                    .padding(16)
                
                // 名刺代わりの本10選作成UI
                VStack {
                    
                    // 見出し
                    Text("名刺代わりの本 / 小説を10冊選ぼう")
                        .font(.title2)
                        .foregroundStyle(.textPrimary)
                    
                    // 10冊中、いくつ選んだか？
                    Text("10冊中\(SelectedBookIDs.count)冊を選択中")
                    
                    // 10選本棚
                    ScrollView {
                        LazyVGrid(columns: [GridItem(), GridItem(), GridItem()]) {
                            ForEach(0 ..< BusinessCardRule.maxSelected) { index in
                                
                                //　SelectedBookIDsでindex番目があれば IDを、なければ nilを返す
                                let bookID = SelectedBookIDs.indices.contains(index) ? SelectedBookIDs[index] : nil
                                let selectedbook = books.first { $0.id == bookID }
                                
                                ShowSelectedBookView(selectedbook: selectedbook, index_: index)
                                    .foregroundStyle(Color.textSecondary)
                            }
                        }
                    }
                    
                    // Xシェアボタン（10冊のときのみ、シェアボタンが出てくる）
                    shareXButton(
                        hasSelection: SelectedBookIDs.count == BusinessCardRule.maxSelected
                        , onSelect: { isShowingSelectBookView = true }
                        , onShare: { isBusinessCardShareView = true }
                    )
                    
                    // ここに選び直すボタンを作成する
                    reSelectBookButton(
                        hasSelection: !SelectedBookIDs.isEmpty
                        , onSelect: { isShowingSelectBookView = true }
                    )
                }
                .padding(30)
                .sheet(isPresented: $isShowingSelectBookView) {
                    SelectBookView(SelectedBookIDs: $SelectedBookIDs)
                        .presentationDetents([.large])
                }
                .navigationDestination(isPresented: $isBusinessCardShareView) {
                    BusinessCardShareView(SelectedBookIDs: SelectedBookIDs)
                }
            }
            .navigationTitle("🪪名刺代わりの本\(BusinessCardRule.maxSelected)選")
            .navigationBarTitleDisplayMode(.inline)
            .padding(.bottom, 20) // タブのための余白
            
        }
        // View切り替え時に当初持っていたIDがあるかどうか？を確認
        .onAppear {
            SelectedBookIDs = SelectedBookIDs.filter { id in books.contains {$0.id == id }}
        }
        .frame(maxWidth: .infinity,  maxHeight: .infinity)
        .background(Color("AppBackground"))
    }
}

// 本を選ぶView
private struct ShowSelectedBookView: View {
    
    let selectedbook: BookRecord?
    let index_: Int
    
    var body: some View {
        if let book = selectedbook {
            // 書影
            BookCoverView(title: book.title, thumbnailURL: book.thumbnailURL)
                .frame(width: 100, height: 150)
        } else {
            // 本を選ぶ枠
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.appBorder)
                    .frame(width: 90, height: 120)
                    .opacity(0.5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                            .opacity(0.5)
                    )
                VStack {
                    Text("+")
                        .padding(3)
                    Text("\(index_ + 1)")
                }
            }
        }
    }
}

// Xへ共有するボタン
private struct shareXButton: View {
    
    let hasSelection: Bool
    let onSelect: () -> Void // 選ぶが押された
    let onShare: () -> Void //「名刺を作成する」が押された
    
    var body: some View {
        Button {
            hasSelection ? onShare() : onSelect()
        } label: {
            Text(hasSelection ? "この本で名刺を作成する" : "名刺の本を選ぶ")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.accentColor)
                .cornerRadius(12)
        }
    }
}

//　本を選び直すボタン
private struct reSelectBookButton: View {
    
    let hasSelection: Bool
    let onSelect: () -> Void // 選ぶが押された
    
    
    var body: some View {
        if hasSelection {
            Button {
                onSelect()
            } label: {
                // 選び直すボタンの見た目
                Text("選び直す")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.accentColor)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.accentLight)                 // 文字の「後ろ」に塗る
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(                                       // 枠線は「前」でOK（線だけ）
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.accentMid, lineWidth: 1.5)
                    )
            }
        }
    }
}

#Preview {
    BusinessCardView()
}
