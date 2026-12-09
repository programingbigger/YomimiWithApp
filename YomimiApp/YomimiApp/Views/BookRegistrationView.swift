//
//  BookManualRegisterView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/04/06.
//　S-04　手動登録

/*
 # 役割
 本の情報を確認・入力して、本棚に登録する画面（S-04 登録）
 ・開かれ方（RegistrationMode：スキャン成功 / スキャン失敗 / 手動）に応じてバナーを出し分ける
 ・スキャン成功時は、取得できた情報（BookAPISummary）を入力欄にあらかじめ入れておく
 ・「本棚に登録する」で入力値から BookRecord を作り、BookRegistrationManager に渡す
 ・登録に失敗したら、Manager が持つ errorMessage を表示する
 
 # 位置
 【フロント側】入力を集めて渡すところまで。入力チェック・重複チェック・保存は Managers 側の仕事
 
 Views/BarcodeScannerView ⇨ Views/⭐️ ⇨ Managers/BookRegistrationManager ⇨ SwiftData()
 */

import SwiftUI
import SwiftData

// 既存のRegistrationModeを拡張する形で、スキャン成功後のバナー表示の規格を設定（modeは画面に影響されてはいけない設計のため、このように記載）
private extension RegistrationMode {
    var bannerColor: Color {
        switch self {
        case .scanned, .manual: .green
        case .scanFailed: .red
        }
    }
    
    var bannerIcon: String {
        switch self {
        case .scanned: "checkmark.circle.fill"
        case .scanFailed: "exclamationmark.triangle.fill"
        case .manual: "square.and.pencil"
        }
    }
    
    var bannerMessage: String {
        switch self {
        case .scanned:    "スキャンに成功しました！\n内容を確認して、本棚に登録しましょう"
        case .scanFailed: "スキャンできませんでした。\nタイトルを入力して登録しましょう"
        case .manual:     "手動で入力します。\nわかる範囲で入力してください"
        }
    }
}

// 登録画面本体
struct BookRegistrationView: View {
    
    // 画面の状態管理
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var manager = BookRegistrationManager()
    
    // フォーム入力値（スキャン成功時は init でプリフィル）
    @State private var title: String
    @State private var author: String
    @State private var publisher: String
    @State private var publishedDate: String
    @State private var memo: String
    @State private var rating: Int?
    @State private var genre: String // ジャンル
    @State private var pageCountText: String = "" // ページ数
    @State private var status: ReadStatus = .tsundoku // 初期値は積読
    @State private var finishedDate: Date = .now // 読了日
    
    @State private var showErrorAlert = false // 登録時エラーフラグ
    
    // 書籍登録
    let mode: RegistrationMode
    let onRegister: () -> Void // 登録できたことを知らせる
    
    init(mode: RegistrationMode, onRegister: @escaping()->Void) {
        self.mode = mode // BookAPISummaryから取得
        _title = State(initialValue:  mode.summary?.title ?? "")
        _author = State(initialValue:  mode.summary?.author ?? "")
        _publisher = State(initialValue:  mode.summary?.publisher ?? "")
        _publishedDate = State(initialValue:  mode.summary?.pubdate ?? "")
        _genre = State(initialValue: "") // 将来的に取得できる予定なので、一応ここに記載しておく
        _memo = State(initialValue: "")
        self.onRegister = onRegister
    }
    
    
    // BookRecord登録用 計算プロパティ
    // メモ
    private var memoToBookRecord: String? {
        if status != .finished {
            nil
        } else {
            memo
        }
    }
    
    // おすすめ度
    private var ratingToBookRecord: Int? {
        if status != .finished {
            nil
        } else {
            rating
        }
    }
    
    // 読了日
    private var finishedDateToBookRecord :Date? {
        if status != .finished {
            nil
        } else {
            finishedDate
        }
    }
    
    // アラートの文
    private var alertMessage:String {
        manager.errorMessage ?? "失敗しました"
    }
    
    var body: some View {
        NavigationStack() {
            ScrollView {
                VStack(spacing: 16) {
                    
                    // スキャン結果に応じたバナーを表示
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(mode.bannerColor)
                            .opacity(0.2)
                            .frame(height: 80)
                        HStack {
                            Image(systemName: mode.bannerIcon)
                                .font(.system(size: 28))
                                .foregroundStyle(mode.bannerColor)
                                .frame(width: 50, height: 50)
                            Text(mode.bannerMessage)
                                .font(.subheadline)
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(16)
                    
                    // 表紙・タイトル・ステータス
                    BookCoverView(title: title
                                  , thumbnailURL: mode.summary?.coverURL
                                  , width: 150
                                  , height: 225
                    )
                    Text(title)
                        .font(.title2)
                        .bold()
                        .multilineTextAlignment(.center)
                    StatusBadgeView(status: status)
                    
                    // 読書記録
                    DetailSectionView(title: "読書記録") {
                        VStack(alignment: .leading, spacing: 12) {
                            // ステータス
                            DetailRowView(label: "ステータス") {
                                Picker("ステータス", selection: $status) {
                                    ForEach(ReadStatus.allCases, id: \.self) {s in Text(s.label).tag(s) }
                                }
                                .tint(status.color)
                                .background(status.color.opacity(0.15))
                                .clipShape(Capsule())
                            }
                            
                            
                            if status == .finished {
                                // 読了日
                                DetailRowView(label: "読了日") {
                                    DatePicker("", selection: $finishedDate, displayedComponents: .date)
                                        .labelsHidden()
                                        .environment(\.locale, Locale(identifier: "ja_JP"))
                                }
                                
                                // おすすめ度
                                DetailRowView(label: "おすすめ度") {
                                    StarRatingView(rating: $rating)
                                        .padding(.horizontal, 10)
                                        .padding(.bottom, 8)
                                }
                                
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 12)
                    }
                    
                    // メモ
                    if status == .finished {
                        DetailSectionView(title: "📝 メモ（感想や思ったことを記録しよう！）") {
                            TextEditor(text: $memo)
                                .frame(minHeight: 120)
                                .scrollContentBackground(.hidden)
                                .padding(.horizontal, 10)
                                .padding(.bottom, 8)
                        }
                    }
                    
                    // 書籍情報
                    DetailSectionView(title: "書籍情報") {
                        VStack(alignment: .leading, spacing: 12) {
                            EditableRowView(label: "タイトル", text: $title)
                            EditableRowView(label: "著者", text: $author)
                            EditableRowView(label: "出版社", text: $publisher)
                            EditableRowView(label: "出版年月", text: $publishedDate)
                            EditableRowView(label: "ジャンル", text: $genre)
                            EditableRowView(label: "ページ数", text: $pageCountText, keyboard: .numberPad)
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 12)
                    }
                    
                    // 登録ボタン
                    Button {
                        
                        // BookRecord 登録処理（タイトルない場合は登録せずにアラート）
                        let book = BookRecord(
                            isbn: mode.summary?.isbn,
                            title: title,
                            author: author,
                            publisher: publisher.nilIfEmpty,
                            publishedDate: publishedDate.nilIfEmpty,
                            genre: genre.nilIfEmpty,
                            thumbnailURL: mode.summary?.coverURL,
                            status: status,
                            finishedDate: finishedDateToBookRecord,
                            rating: ratingToBookRecord,
                            memo: memoToBookRecord,
                            pageCount: Int(pageCountText)
                        )
                        if manager.register(book, in: modelContext) {
                            dismiss()
                            onRegister() // 登録完了を通知し現在の画面を閉じる
                        } else {
                            showErrorAlert = true
                        }
                        
                    } label: {
                        Text("📚本棚に登録する")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 150)
                            .padding(.vertical, 16)
                            .background(Color("AccentColor"))
                            .cornerRadius(12)
                    }
                }
                .padding()
            }
            .background(Color(.appBackground))
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: 50)
            }
            .navigationTitle("本を手動で登録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
            .alert(alertMessage, isPresented: $showErrorAlert) {
                Button("閉じる", role: .cancel) {}
            }
        }
    }
}

#Preview {
    BookRegistrationView(mode: .manual, onRegister: {})
}


//#if DEBUG
//.onAppear{ // 画面に一回だけ現れるやつ
//    print("🟠 [BookRegistrationView] 受け取り: success=\(mode.id), title=\(mode.summary?.title ?? "nil")")
//}
//    #endif
