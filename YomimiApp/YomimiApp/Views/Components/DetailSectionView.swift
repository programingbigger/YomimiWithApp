//
//  DetailSectionView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/09.
//

/*
 # 役割
 小見出しつきの白いカードを表示する部品（詳細画面の「メモ」「読書記録」「書籍情報」など）
 ・title を小見出しとして上に出し、その下に { } で渡された中身を並べる
 ・背景は AppSurface、枠は AppBorder の色アセットを使う（ダークモードでも色が切り替わる）
 ・{ } で中身を受け取れるように、@ViewBuilder 付きの init を持つ
 
 # 位置
 【フロント側】部品。渡された中身を、カードに入れて表示するだけ
 
 BookDetailView ⇨ Components/⭐️（登録画面でも使う予定）
 */

import SwiftUI

struct DetailSectionView<Content: View>: View {
    
    let title: String
    let content: Content
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(Color(.textSecondary))
                .padding(.horizontal, 14)
                .padding(.top, 10)
                .padding(.bottom, 6)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.appSurface))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.appBorder)))
    }
}
