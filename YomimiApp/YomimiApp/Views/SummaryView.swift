//
//  SummaryView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/05.
//

import SwiftUI

struct SummaryView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("あなたの読書をふりかえるレポートを準備中です。\nこんな内容を載せる予定です。")
                }
                
                Section("📚 本の数") {
                    Text("登録した本と、読了・読中・積読・読みたい本の冊数")
                }
                
                Section("✍️ よく読む著者 TOP5") {
                    Text("登録した本が多い著者を、上から5人")
                }
                
                Section("🗓️ 月ごとの読了") {
                    Text("毎月、何冊読み終えたか")
                }
                
                Section {
                    Text("※今はイメージです。数字はまだ表示されません。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("📊レポート")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    SummaryView()
}
