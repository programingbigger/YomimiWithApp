//
//  DetailRow.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/09.
//
// 後々使われなくなって削除するけど、残しておく。入れ替えができたときに削除する

import SwiftUI

struct DetailRowLableView: View {
    
    let label: String
    let value: String?
    private var displayValue: String {
        guard let value, !value.isEmpty else { return "ー" } // nilまたは空文字のとき"ー"
        return value
    }
    
    var body: some View {
#if DEBUG
        let _ = print("【DetailRowLableView】起動")
        let _ = print("【DetailRowLableView】\(label)")
#endif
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
