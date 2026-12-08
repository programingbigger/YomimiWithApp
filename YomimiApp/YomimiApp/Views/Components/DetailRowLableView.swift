//
//  DetailRowLableView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/09.
//
// 後々使われなくなって削除するけど、残しておく。入れ替えができたときに削除する

/*
 # 役割
 「項目名 ＋ 文字」を横に並べて表示するだけの1行の部品（例：著者、出版社、出版年月）
 ・value が nil または空文字のときは「ー」を表示する
 ・編集はできない（編集する行は EditableRowView）
 
 # 位置
 【フロント側】部品。渡された値を表示するだけ
 
 BookDetailView ⇨ Components/⭐️
 */

import SwiftUI

struct DetailRowLableView: View {
    
    let label: String
    let value: String?
    private var displayValue: String {
        guard let value, !value.isEmpty else { return "ー" } // nilまたは空文字のとき"ー"
        return value
    }
    
    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.caption)
                .foregroundStyle(Color(.textSecondary))
                .frame(width: 70, alignment: .leading)
            Text(displayValue)
                .font(.body)
        }
    }
}
