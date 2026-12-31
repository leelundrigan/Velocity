//
//  TaskEstimate+Display.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/31/26.
//

import SwiftUI

extension TaskEstimate {
    var label: LocalizedStringResource {
        switch self {
        case .quick:  "Quick"
        case .short:  "Short"
        case .medium: "Medium"
        case .long:   "Long"
        }
    }
    
    var menuImage: ImageResource {
        switch self {
        case .quick:  .estimateMenuQuick
        case .short:  .estimateMenuShort
        case .medium: .estimateMenuMedium
        case .long:   .estimateMenuLong
        }
    }
}
