import Foundation
import SwiftUI
import Combine

@MainActor
class IdeasViewModel: ObservableObject {
    @Published var ideas: [EchoKitClient.Idea] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedStatus: EchoKitClient.IdeaStatus?
    
    nonisolated let client: EchoKitClient
    
    init(client: EchoKitClient) {
        self.client = client
    }
    
    func loadIdeas() async {
        isLoading = true
        errorMessage = nil
        
        let status = selectedStatus
        
        do {
            ideas = try await client.getIdeas(status: status, onlyApproved: true)
        } catch is CancellationError {
            // Task was cancelled, ignore
        } catch {
            errorMessage = "Failed to load ideas: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func submitIdea(title: String, body: String?) async {
        do {
            let newIdea = try await client.createIdea(title: title, body: body)
            ideas.insert(newIdea, at: 0)
        } catch is CancellationError {
            // Task was cancelled, ignore
        } catch {
            errorMessage = "Failed to submit idea: \(error.localizedDescription)"
        }
    }
    
    func vote(on idea: EchoKitClient.Idea) async {
        do {
            try await client.vote(on: idea.id)
            await loadIdeas()
        } catch is CancellationError {
            // Task was cancelled, ignore
        } catch {
            errorMessage = "Failed to vote: \(error.localizedDescription)"
        }
    }
}
