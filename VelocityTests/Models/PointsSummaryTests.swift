//
//  PointsSummaryTests.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/17/26.
//
import Foundation
import SwiftData
import Testing
@testable import Velocity

@MainActor
struct PointsSummaryTests {
    
    let container: ModelContainer
    let context: ModelContext
    
    init() throws {
        container = try VelocitySchema.makeContainer(inMemory: true)
        context = container.mainContext
    }
    
    @Test(arguments: [
        ([.quick, .short, .medium, .long], 4, 10),
        ([], 0, 0)
    ] as [([TaskEstimate], Int, Int)])
    func countsTasksAndAddsUpTheirPoints(estimates: [TaskEstimate], count: Int, points: Int) {
        let tasks = estimates.map { TaskItemFactory.make(in: context, estimate: $0) }
        let summary = PointsSummary(tasks: tasks)
        #expect(summary.count == count)
        #expect(summary.points == points)
    }
}
