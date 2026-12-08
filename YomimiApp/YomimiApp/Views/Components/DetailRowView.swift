//
//  DetailRowView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/08.
//

import SwiftUI

struct DetailRowView<Content: View>: View {
    
    let label: String
    let content: Content // View系を載せる
    
    init(label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }
    
    var body: some View {
        #if DEBUG
        let _ = print("【DetailRowView】起動")
        let _ = print("【DetailRowView】\(label)")
        #endif
        HStack(alignment: .top) {
            Text(label)
                .font(.caption)
                .foregroundStyle(Color(.textSecondary))
                .frame(width: 70, alignment: .leading)
            content
        }
    }
}
