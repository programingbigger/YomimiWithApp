//
//  EditableRowView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/08.
//

/*
 # 役割
 「項目名 ＋ ✏️ ＋ 入力欄」の、編集できる1行の部品（例：ジャンル、ページ数）
 ・入力した文字は、呼び出し元の下書き（@Binding の text）を書き換える
 ・keyboard でキーボードの種類を変えられる（ページ数は .numberPad。初期値は .default）
 
 # 位置
 【フロント側】部品。値を保存するのは呼び出し元（BookDetailView の save）の仕事
 
 BookDetailView ⇔ Components/⭐️（登録画面でも使う予定）
 */

import SwiftUI

struct EditableRowView: View {
    
    let label: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    
    var body: some View {
        HStack(alignment:.top) {
            Text(label)
                .font(.caption)
                .foregroundStyle(Color(.textSecondary))
                .frame(width: 70, alignment: .leading)
            Image(systemName: "pencil")
                .font(.caption)
                .foregroundStyle(Color(.textTertiary))
            TextField("未入力", text: $text)
                .font(.body)
                .keyboardType(keyboard)
        }
    }
}
