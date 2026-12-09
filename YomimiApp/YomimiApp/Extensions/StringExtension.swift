//
//  ParametersToSave.swift
//  YomimiApp
//
//  Created by 奈宮史典 on 2026/12/09.
//

import Foundation

extension String {
    
    // BookRecord登録用拡張機能 登録の便宜を図るため
    var nilIfEmpty: String? {
        if self.isEmpty {
            nil
        } else {
            self
        }
    }
}
