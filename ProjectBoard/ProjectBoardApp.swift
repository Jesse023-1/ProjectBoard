//
//  ProjectBoardApp.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//

import SwiftUI
import SwiftData

@main
struct ProjectBoardApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(
            for: [
                Project.self,
                Task.self
            ]
        )
    }
}
