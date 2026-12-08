//
//  BookDetailView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/04/06.
//　S-05　本詳細

/*
 # 役割
 1冊の本の詳細を見て、メモとおすすめ度を編集する画面（S-05 本詳細）
 ・渡された BookRecord の中身（表紙 / タイトル / 書籍情報）を表示する
 ・メモとおすすめ度は「下書き（draft）」として持ち、「登録」を押したときだけ BookRecord へ書き戻す
 ・編集の途中で戻ろうとしたら、破棄していいかを確認する
 
 # 位置
 【フロント側】ただし保存（save 関数）もこのファイル内で行っており、Managers は通していない
 　⇨ この画面は「フロント側 ＋ 処理側（保存）」の両方を持っている
 
 Views/BookshelfView ⇨ Views/⭐️ ⇨ SwiftData()
 */

import SwiftUI
import SwiftData

// 白いカード（小見出し + 中身）
//private struct DetailSection<Content: View>: View {
//    let title: String
//    let content: Content
//    
//    init(title: String, @ViewBuilder content: () -> Content) {
//        self.title = title
//        self.content = content()
//    }
//    
//    var body: some View {
//        VStack(alignment: .leading, spacing: 0) {
//            Text(title)
//                .font(.caption)
//                .fontWeight(.semibold)
//                .foregroundStyle(Color(.textSecondary))
//                .padding(.horizontal, 14)
//                .padding(.top, 10)
//                .padding(.bottom, 6)
//            content
//        }
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .background(Color(.appSurface))
//        .clipShape(RoundedRectangle(cornerRadius: 12))
//        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.appBorder)))
//    }
//}

//// 書籍情報のカラム名 + BookRecordから取得した情報を載せる
//private struct DetailRow: View {
//    
//    let label: String
//    let value: String?
//    
//    private var displayValue: String {
//        guard let value, !value.isEmpty else { return "ー" } // nilまたは空文字のとき"ー"
//        return value
//    }
//    
//    var body: some View {
//        HStack(alignment: .top) {
//            Text(label)
//                .font(.caption)
//                .foregroundStyle(Color(.textSecondary))
//                .frame(width: 70, alignment: .leading)
//            Text(displayValue)
//                .font(.body)
//        }
//    }
//}

//// 読書記録 +BookRecordから取得した情報を載せる
//private struct DetailRowView<Content: View>: View {
//    
//    let label: String
//    let content: Content // View系を載せる
//    
//    init(label: String, @ViewBuilder content: () -> Content) {
//        self.label = label
//        self.content = content()
//    }
//    
//    var body: some View {
//        HStack(alignment: .top) {
//            Text(label)
//                .font(.caption)
//                .foregroundStyle(Color(.textSecondary))
//                .frame(width: 70, alignment: .leading)
//            content
//        }
//    }
//}

//// 編集できる行（右に✏️マーク）
//private struct EditableRow: View {
//    let label: String
//    @Binding var text: String
//    var keyboard: UIKeyboardType = .default
//    
//    var body: some View {
//        HStack(alignment:.top) {
//            Text(label)
//                .font(.caption)
//                .foregroundStyle(Color(.textSecondary))
//                .frame(width: 70, alignment: .leading)
//            Image(systemName: "pencil")
//                .font(.caption)
//                .foregroundStyle(Color(.textTertiary))
//            TextField("未入力", text: $text)
//                .font(.body)
//                .keyboardType(keyboard)
//        }
//    }
//}

// 詳細画面（本体）
struct BookDetailView: View {
    
    // 書籍情報の読み取り
    let book: BookRecord
    
    // 編集中の下書き（「完了」を押下するまで、bookに書き込まない）
    @State private var draftMemo: String // TextEditorはBinding<String>のため、オプショナル型はつけない（以下同じ）
    @State private var draftstatus: ReadStatus
    @State private var draftfinishedDate: Date
    @State private var draftRating: Int?
    //    @State private var draftTitle: String
    //    @State private var draftAuthor: String // 著者の編集は様子を見て判断。運用や色々な人に聞いてみて、著者名をわざわざ変えたくなるのか？で様子見
    @State private var draftGenre: String
    @State private var draftPageCount: String
    
    @Environment(\.modelContext) private var modelContext // 保存の窓口
    @Environment(\.dismiss) private var dismiss
    @State private var showDiscardAlet = false // アラートポップアップ判定
    @State private var showSaveError = false // 保存に失敗したとき判定
    @State private var showDeleteBook = false // 本の削除判定
    
    // 初期化（BookDetailViewを開いた瞬間に、現在のbookRecordの情報を受け取る）
    init(book: BookRecord) {
        self.book = book
        _draftMemo = State(initialValue: book.memo ?? "")
        _draftstatus = State(initialValue: book.status)
        _draftfinishedDate = State(initialValue: book.finishedDate ?? .now)
        _draftRating = State(initialValue: book.rating)
        //        _draftTitle = State(initialValue: book.title)
        //        _draftAuthor = State(initialValue: book.author)
        _draftGenre = State(initialValue: book.genre ?? "")
        _draftPageCount = State(initialValue: book.pageCount.map(String.init) ?? "")
    }
    
    // ジャンル
    private var draftGenreToSave: String? {
        if draftGenre.isEmpty {
            nil
        } else {
            draftGenre
        }
    }
    
    // 読了日
    private var finishedDateToSave: Date? {
        if draftstatus == .finished {
            draftfinishedDate
        } else {
            nil
        }
    }
    
    // 編集があったことを検知する
    private var hasChanges: Bool {
        draftMemo != (book.memo ?? "")
        || draftstatus != book.status
        || finishedDateToSave != book.finishedDate
        || draftRating != book.rating
        //        || draftTitle != book.title
        //        || draftAuthor != book.author
        || draftGenreToSave != book.genre
        || draftPageCount != (book.pageCount.map(String.init) ?? "")
    }
        
    var body: some View {
        
        ScrollView {
            VStack(spacing: 16) {
                
                // 表紙・タイトル・ステータス
                BookCoverView(title: book.title
                              , thumbnailURL: book.thumbnailURL
                              , width: 150
                              , height: 225
                )
                Text(book.title)
                    .font(.title2)
                    .bold()
                    .multilineTextAlignment(.center)
                StatusBadgeView(status: book.status)
                
                // メモ
                DetailSectionView(title: "📝 メモ（感想や思ったことを記録しよう！）") {
                    TextEditor(text: $draftMemo)
                        .frame(minHeight: 120)
                        .scrollContentBackground(.hidden)
                        .padding(.horizontal, 10)
                        .padding(.bottom, 8)
                }
                
                // 読書記録
                DetailSectionView(title: "読書記録") {
                    
                    VStack(alignment: .leading, spacing: 12) {
                        // ステータス
                        HStack {
                            DetailRowView(label: "ステータス") {
                                Picker("ステータス", selection: $draftstatus) {
                                    ForEach(ReadStatus.allCases, id: \.self) {s in Text(s.label).tag(s) }
                                }
                                .tint(draftstatus.color)
                                .background(draftstatus.color.opacity(0.15))
                                .clipShape(Capsule())
                            }
                        }
                        
                        // 読了日
                        HStack {
                            Text("読了日")
                            
                            // ステータスが読了の時だけ選べるようにして、それ以外は-にする
                            if draftstatus == .finished {
                                DatePicker("読了日", selection: $draftfinishedDate, displayedComponents: .date)
                            } else {
                                Text("ー")
                            }
                        }
                        
                        // おすすめ度
                        HStack {
                            DetailRowView(label: "おすすめ度") {
                                StarRatingView(rating: $draftRating)
                                    .padding(.horizontal, 10)
                                    .padding(.bottom, 8)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
                
                // 書籍情報
                DetailSectionView(title: "書籍情報") {
                    VStack(alignment: .leading, spacing: 12) {
                        DetailRowLableView(label: "著者", value: book.author)
//                        EditableRow(label: "著者", text: $draftAuthor) // へインフォーメーションとして、「〜様や愛称など」といった好きな名前への変更ができる旨を後々記載する
                        DetailRowLableView(label: "出版社", value: book.publisher)
                        DetailRowLableView(label: "出版年月", value: book.publishedDate)
//                        DetailRow(label: "ページ数", value: book.pageCount.map { "\($0)ページ" })
//                        DetailRow(label: "ジャンル", value: book.genre)
                        EditableRowView(label: "ジャンル", text: $draftGenre)
                        EditableRowView(label: "ページ数", text: $draftPageCount, keyboard: .numberPad)
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
                
                // 本のデータを削除
                Button() {
                    showDeleteBook = true
                } label: {
                    HStack() {
                        Image(systemName: "trash")
                        Text("この本を削除する")
                            .foregroundStyle(Color(.red))
                            .bold()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding()
        }
        .background(Color(.appBackground))
        .scrollDismissesKeyboard(.immediately)
        .navigationTitle("本詳細")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button() {
                    if hasChanges {
                        showDiscardAlet = true
                    } else {
                        dismiss()
                    }
                } label: {
                    Image(systemName: "chevron.backward")
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("登録") { save() }
            }
        }
        .alert("変更を破棄しますか？", isPresented: $showDiscardAlet) {
            Button("破棄する", role: .destructive) { dismiss() }
            Button("編集を続ける", role: .cancel) {}
        } message: {
            Text("保存されていない変更は失われます。")
        }
        .alert("この本を本当に削除しますか？", isPresented: $showDeleteBook) {
            Button("削除する", role: .destructive) {
                // 本の削除
                modelContext.delete(book)
                do {
                    try modelContext.save()
                    dismiss()
                } catch {
                    showSaveError = true
                }
                
            } // ここに削除処理と画面遷移を記載
            Button("キャンセル", role: .cancel) {}
        }message: {
            Text("この操作は取り消せません")
        }
        .alert("失敗しました", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        }
    }
    
    // 完了：下書きをbookに描き戻して保存する
    private func save() {
//        book.author = draftAuthor
        book.memo = draftMemo.isEmpty ? nil : draftMemo
        book.rating = draftRating
        book.finishedDate = finishedDateToSave
        book.status = draftstatus
        book.pageCount = Int(draftPageCount)
        book.genre = draftGenreToSave
        book.updatedAt = .now // 更新日
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            showSaveError = true
        }
    }
}

#Preview {
    NavigationStack {
        BookDetailView(book: BookRecord(title: "プレビュー用の本",
                                        author: "著者名",
                                        publisher: "出版社",
                                        publishedDate: "202004",
                                        genre: nil,
                                        pageCount: nil))
    }
}
