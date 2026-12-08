//
//  EditableRow.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/08.
//

import SwiftUI

struct EditableRowView: View {
    
    let label: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    
    var body: some View {
        #if DEBUG
        let _ = print("【EditableRowView】起動")
        let _ = print("【EditableRowView】\(text)")
        #endif
        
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
