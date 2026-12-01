//
//  String+BlankTests.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/1/26.
//

import Testing
@testable import Velocity

struct StringBlankTests {
    
    @Test(arguments: ["", " ", "\n\t"])
    func isBlank(_ text: String) {
        #expect(text.isBlank)
    }
    
    @Test(arguments: ["a", " a "])
    func isNotBlank(_ text: String) {
        #expect(!text.isBlank)
    }
}
