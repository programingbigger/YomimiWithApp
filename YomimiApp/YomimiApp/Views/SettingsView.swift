//
//  SettingsView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/04/06.
//　S-09　設定

/*
 # 役割
 プロフィールやアプリの設定を行う画面（S-09 設定）
 ・ダークモードのトグルを切り替えると、isDarkMode（端末に保存される設定値）が書き換わる
 ・プロフィール / 通知 / データ削除は、現在は見た目のみ（冊数も仮の固定値）
 
 # 位置
 【フロント側】設定値を書き換えるだけ。アプリ全体への反映は RootView の仕事
 
 Views/⭐️（トグル）⇨ isDarkMode ⇨ Views/RootView（アプリ全体に反映）
 */

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext // 保存の窓口
    @Environment(\.dismiss) private var dismiss
    @AppStorage("isDarkMode") private var isDarkMode = false
    @Query private var books: [BookRecord]
    @State private var isShowingDeleteAlert: Bool = false
    @State private var showSaveError = false // 保存に失敗したとき判定
    
    var body: some View {
        NavigationStack {
            
            Divider()
            
            Spacer()
            
            ScrollView {
                VStack {
                    
                    // アプリ設定
                    DetailSectionView(title: "スクリーンモード") {
                        VStack(alignment: .leading, spacing: 12) {
                            DetailRowView(label: "切り替え") {
                                Toggle("", isOn: $isDarkMode)
                                    .labelsHidden()
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 12)
                    }
                    .padding(16)
                    
                    // データ
                    DetailSectionView(title: "登録データ") {
                        VStack(alignment: .center) {
                            Button {
                                isShowingDeleteAlert = true
                            } label: {
                                Text("🗑️すべてのデータを削除")
                                    .foregroundStyle(Color(.red))
                                    .bold()
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 12)
                    }
                    .padding(.horizontal, 16)
                }
            }
            .navigationTitle("⚙️アプリ設定")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button() {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.backward")
                    }
                }
            }
            
        }
        .frame(maxWidth: .infinity,  maxHeight: .infinity)
        .background(Color("AppBackground"))
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .alert("本当に全てのデータを削除しますか？", isPresented: $isShowingDeleteAlert) {
            Button("削除する", role: .destructive) { deleteAllItems() }
            Button("キャンセル", role: .cancel) {}
        }message: {
            Text("削除をすると登録した全ての本データが消滅します。")
        }
        .alert("失敗しました", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        }
    }
    
    // データ削除処理
    private func deleteAllItems() {
        do {
            try modelContext.delete(model: BookRecord.self)
            try modelContext.save()
            dismiss()
        } catch {
            showSaveError = true
        }
    }
}

#Preview {
    SettingsView()
}
