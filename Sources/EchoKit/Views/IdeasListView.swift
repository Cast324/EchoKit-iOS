import SwiftUI

public struct IdeasListView: View {
    @StateObject private var viewModel: IdeasViewModel
    @State private var showingNewIdea = false
    
    public init(client: EchoKitClient) {
        _viewModel = StateObject(wrappedValue: IdeasViewModel(client: client))
    }
    
    public var body: some View {
        NavigationView {
            List {
                if let errorMessage = viewModel.errorMessage {
                    Section {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            Text(errorMessage)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section {
                    Picker("Filter by Status", selection: $viewModel.selectedStatus) {
                        Text("All").tag(nil as EchoKitClient.IdeaStatus?)
                        ForEach(EchoKitClient.IdeaStatus.allCases, id: \.self) { status in
                            Text(status.displayName).tag(status as EchoKitClient.IdeaStatus?)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                .onChange(of: viewModel.selectedStatus) {
                    Task {
                        await viewModel.loadIdeas()
                    }
                }
                
                Section {
                    ForEach(viewModel.ideas) { idea in
                        NavigationLink {
                            IdeaDetailView(client: viewModel.client, ideaId: idea.id)
                        } label: {
                            IdeaRow(idea: idea) {
                                Task {
                                    await viewModel.vote(on: idea)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Ideas")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingNewIdea = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .refreshable {
                await viewModel.loadIdeas()
            }
            .task {
                await viewModel.loadIdeas()
            }
            .sheet(isPresented: $showingNewIdea) {
                NewIdeaView { title, body in
                    await viewModel.submitIdea(title: title, body: body)
                    showingNewIdea = false
                }
            }
            .overlay {
                if viewModel.isLoading && viewModel.ideas.isEmpty {
                    ProgressView()
                }
            }
        }
    }
}