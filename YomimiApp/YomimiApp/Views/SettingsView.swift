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

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    var body: some View {

        
        NavigationStack {
            
            Divider()
            
            Spacer()
            
            ScrollView {
                VStack {
                    
                    // アプリ設定
                    VStack {
                        HStack {
                            Text("アプリ設定")
                            Spacer()
                        }
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.08), radius: 8, y:2)
                                .frame(height: 150)
                            VStack {
                                Toggle("ダークモード", isOn: $isDarkMode)
                                Text("通知設定")
                            }
                        }
                    }.padding(16)
                    
                    // データ
                    VStack {
                        HStack {
                            Text("データ")
                            Spacer()
                        }
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.08), radius: 8, y:2)
                                .frame(height: 150)
                            VStack() {
                                Text("🗑️すべてのデータを削除")
                                    .foregroundStyle(Color(.red))
                                    .bold()
                            }
                        }
                    }.padding(16)
                }
            }
            .navigationTitle("⚙️設定")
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
    }
}

#Preview {
    SettingsView()
}
