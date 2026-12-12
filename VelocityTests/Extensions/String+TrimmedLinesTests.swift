//
//  String+TrimmedLinesTests.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/12/26.
//

import Testing
@testable import Velocity

struct StringTrimmedLinesTests {
    
    @Test(arguments: [
        ("Milk\n",       ["Milk", ""]),
        ("Milk\n\nEggs", ["Milk","","Eggs"]),
        ("\n",           ["",""]),
        ("Buy \nmilk",   ["Buy","milk"]),
        ("\nMilk",       ["","Milk"]),
        ("Milk\nEggs\n", ["Milk","Eggs",""]),
        ("Milk\r\nEggs", ["Milk","","Eggs"]),
    ])
    func trimmedLines(_ text: String, expected: [String]) {
        #expect(text.trimmedLines() == expected)
    }
}
