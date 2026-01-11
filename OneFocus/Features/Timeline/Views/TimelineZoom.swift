//
//  TimelineZoom.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import Foundation


enum TimelineZoom: Equatable {
    case day(Date)
    case week(Date)    // startOfWeek
    case month(Date)   // startOfMonth
    case stats
}
