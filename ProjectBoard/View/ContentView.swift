//
//  ContentView.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//
import SwiftUI
import SwiftData

struct ContentView: View {

    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ProjectView(context: modelContext)
    }
}

#Preview {
    ContentView()
        .modelContainer(
            for: [
                Project.self,
                Task.self
            ],
            inMemory: true
        )
}
