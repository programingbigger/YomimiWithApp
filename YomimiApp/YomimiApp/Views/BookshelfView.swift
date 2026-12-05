//
//  ContentView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/04/06.
//　S-01　本棚（ホーム）

/*
 # 役割
 登録した本を一覧で見せる画面（S-01 本棚）
 ・SwiftData に保存された本（BookRecord）を @Query で読み出して並べる
 ・ステータス（読了 / 読中 / 積読 / 読みたい）のチップで絞り込む
 ・本をタップすると本詳細（BookDetailView）へ進む
 
 # 位置
 【フロント側】表示が中心。読み出しは @Query が自動で行うので、Managers は通していない
 
 SwiftData(BookRecord) ⇨ Views/⭐️ ⇨ Views/BookDetailView
 
 # 補足
 検索窓（searchBookTitle）は入力欄の表示のみで、絞り込みにはまだ使っていない
 */

import SwiftUI
import SwiftData

struct BookshelfView: View {
    
    @State var searchBookTitle: String = ""
    @State private var selectedStatus: ReadStatus? = nil // nilの場合は「すべて」となる
    @State var isShowingSettingView: Bool = false
    @Query(sort: \BookRecord.createdAt, order: .reverse) private var books: [BookRecord]
    
    // 本に対するステータスで絞った場合と「すべて」の場合の分岐
    private var filteredBooks: [BookRecord] {

        if let status = selectedStatus {
            return books.filter { $0.status == status }
        } else {
            return books
        }
    }
    
    var body: some View {
        NavigationStack {
            
            VStack {
                
                Divider()
                
                // 検索窓
                TextField("タイトル・著者で検索", text: $searchBookTitle)
                    .padding()
                    .background(Color(.appSurface))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding()
                
                // タグ &　絞り込み
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        StatusFilterChip(
                            title: "すべて"
                            , count: books.count
                            , color: nil
                            , isSelected: selectedStatus == nil) {
                                selectedStatus = nil
                            }
                        
                        ForEach(ReadStatus.allCases, id: \.self) { status in
                                StatusFilterChip(
                                    title: status.label
                                    , count: books.filter { $0.status == status }.count
                                    , color: status.color
                                    , isSelected: selectedStatus == status) {
                                        selectedStatus = status
                                    }
                        }
                    }
                    .padding(.horizontal)
                }
                
                //ヒント
                Text("💡読み終わったら「読中」→本をタップ→ステータス変更")
                
                // 本棚一覧
                if filteredBooks.isEmpty {
                    ContentUnavailableView(
                        books.isEmpty ? "まだ本がありません" : "この条件の本はありません"
                        , systemImage: "books.vertical"
                        , description: Text(books.isEmpty ? "下のカメラボタンから、最初の１冊を登録しよう！" : "別のタグを選ぶか、「すべて」に戻してください")
                    )
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible(), alignment: .top)
                                            , GridItem(.flexible(), alignment: .top)
                                            , GridItem(.flexible(), alignment: .top)]) {
                            ForEach(filteredBooks) { book in
                                NavigationLink {
                                    BookDetailView(book: book)
                                } label: {
                                    VStack(alignment: .leading) {
                                        
                                        // 書影
                                        BookCoverView(title: book.title, thumbnailURL: book.thumbnailURL)
                                            .frame(width: 100, height: 150)
                                        
                                        // 書籍タイトル
                                        Text(book.title)
                                            .font(.caption) // キャプションモード
                                            .lineLimit(2) // 最大2行に制限
                                        
                                        // ステータスバッジ(読みたい!や読了など)
                                        StatusBadgeView(status: book.status)
                                    }
                                    .frame(maxWidth: 100, alignment: .leading)
                                    
                                }
                                .buttonStyle(.plain) // リンクの青文字化を防ぐ
                            }
                        }
                    }
                    .padding(.bottom, 20) // 本タブのための余白
                }
                
                
                Divider()
                
            }
            .navigationTitle("📚本棚")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button() {
                        isShowingSettingView = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }

                }
            }
            .background(Color("AppBackground"))
            .fullScreenCover(isPresented: $isShowingSettingView) {
                SettingsView()
            }
        }
    }
}

#Preview {
    BookshelfView()
}
