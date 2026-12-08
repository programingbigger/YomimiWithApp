//
//  DetailSectionView.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/09.
//

import SwiftUI

struct DetailSectionView<Content: View>: View {
    
    let title: String
    let content: Content
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
#if DEBUG
        let _ = print("【DetailSectionView】起動")
        let _ = print("【DetailSectionView】\(title)")
#endif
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
