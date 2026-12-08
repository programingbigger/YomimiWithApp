//
//  DetailRowView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/08.
//

/*
 # 役割
 「項目名 ＋ 好きな部品」を横に並べる1行の部品（例：ステータスの Picker、おすすめ度の星）
 ・左に label（項目名）、右に { } で渡された View を並べる
 ・{ } で中身を受け取れるように、@ViewBuilder 付きの init を持つ
 
 # 位置
 【フロント側】部品。値の書き換えは、中に入れた部品と呼び出し元の仕事
 
 BookDetailView ⇨ Components/⭐️（登録画面でも使う予定）
 */

import SwiftUI

struct DetailRowView<Content: View>: View {
    
    let label: String
    let content: Content // View系を載せる
    
    init(label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }
    
    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.caption)
                .foregroundStyle(Color(.textSecondary))
                .frame(width: 70, alignment: .leading)
            content
        }
    }
}
