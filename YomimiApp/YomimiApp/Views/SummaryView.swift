//
//  SummaryView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/05.
//

import SwiftUI
import SwiftData

struct SummaryView: View {
    
    @Query private var books: [BookRecord]
    
    // 著者でグループ化
    private var groupedAuthorBooks: Dictionary<String, [BookRecord]> {
        Dictionary(grouping: books.filter{!$0.author.isEmpty}, by: {$0.author})
    }
    
    // 冊数順で降順に並べ替え、先頭5つを表示
    // 同率の場合は、著者で昇順
    private var sortedAuthorBooks: [Dictionary<String, Int>.Element] {
        Array(
            groupedAuthorBooks.mapValues{ $0.count }
                .sorted(by: { first, second in
                    if first.value != second.value { first.value > second.value }
                    else {  first.key < second.key }
                })
                .prefix(5)
        )
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                Section {
                    Text("あなたの読書をふりかえるレポートを準備中です。\nこんな内容を載せる予定です。")
                }
                
                DetailSectionView(title: "📚 本の数") {
                    VStack(alignment: .leading, spacing: 12) {
                        
                        // ここにbookがない場合は、まだ登録されている本がないことを伝える文章が表示されるように改修する
                        
                        DetailRowView(label: "登録した本") { Text("\(books.count)冊") }
                        ForEach(ReadStatus.allCases, id: \.self) { status in
                            DetailRowView(label: "\(status.label)の本") { Text("\(books.filter{$0.status == status}.count)冊") }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
                .padding(16)
                
                DetailSectionView(title: "✍️ よく登録する著者 TOP5") {
                    
                    // ここにbookがない場合は、まだ登録されている本がないことを伝える文章が表示されるように改修する。ここはbookのBookRecordが5冊満たなくても、途中経過だけでも表示されるようにする
                    // あとはデータのクレンジング。つまりは著者名のクレンジングが必要
                    
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(sortedAuthorBooks.enumerated(), id: \.element.key) { index, item in
                            DetailRowView(label: "\(index+1) 位") {
                                Text("\(item.key)　\(item.value) 冊")
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
                .padding(16)
                
                Section("🗓️ 月ごとの読了") {
                    Text("毎月、何冊読み終えたか")
                }
                
                Section {
                    Text("※今はイメージです。数字はまだ表示されません。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity,  maxHeight: .infinity)
            .background(Color(.appBackground))
            .navigationTitle("📊レポート")
            .navigationBarTitleDisplayMode(.inline)
//            .onAppear{
//                #if DEBUG
//                #endif
//            }
        }
    }
}

#Preview {
    SummaryView()
}
