//
//  ProjectView.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//

import SwiftUI
import SwiftData

struct ProjectView: View {

    private let context: ModelContext

    @State private var viewModel: ProjectViewModel
    @State private var showingAddProject = false

    init(context: ModelContext) {
        self.context = context

        let repository = SwiftDataProjectRepository(
            context: context
        )

        _viewModel = State(
            initialValue: ProjectViewModel(
                repository: repository
            )
        )
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)

                    TextField(
                        "Search projects...",
                        text: $viewModel.searchText
                    )
                }
                .padding()
                .background(.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                if viewModel.projects.isEmpty {
                    ContentUnavailableView(
                        "No Projects",
                        systemImage: "folder",
                        description: Text(
                            "Create your first project."
                        )
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.projects) { project in
                                NavigationLink {
                                    ProjectDetailView(
                                        project: project,
                                        context: context
                                    )
                                } label: {
                                    ProjectRowView(project: project)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding()
            .navigationTitle("Projects")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddProject = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddProject) {
                AddProjectView(viewModel: viewModel)
            }

            .alert(
                "Error",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.clearError() } }
                )
            ) {
                Button("OK") {
                    viewModel.clearError()
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .onAppear {
                viewModel.fetchProjects()
            }
        }
    }
}
