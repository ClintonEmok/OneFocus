//
//  Item.swift
//  OneFocus
//
//  Created by Clinton Emok on 03/01/2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
