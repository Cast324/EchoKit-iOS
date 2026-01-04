import Foundation
import SwiftUI
import Combine

@MainActor
class IdeaDetailViewModel: ObservableObject {
    @Published var ideaDetail: EchoKitClient.IdeaDetail?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSubmittingComment = false
    
    nonisolated let client: EchoKitClient
    let ideaId: UUID
    private var loadTask: Task<Void, Never>?
    
    init(client: EchoKitClient, ideaId: UUID) {
        self.client = client
        self.ideaId = ideaId
    }
    
    func loadDetail(forceRefresh: Bool = false) async {
        loadTask?.cancel()
        
        loadTask = Task { @MainActor in
            self.isLoading = true
            self.errorMessage = nil
            
            do {
                let newDetail = try await self.client.getIdeaDetail(ideaId: self.ideaId)
                
                guard !Task.isCancelled else {
                    return
                }
                
                self.ideaDetail = newDetail
            } catch {
                guard !Task.isCancelled else {
                    return
                }
                
                self.errorMessage = "Failed to load idea: \(error.localizedDescription)"
            }
            
            self.isLoading = false
        }
        
        await loadTask?.value
    }
    
    func vote() async {
        do {
            try await client.vote(on: ideaId)
            await loadDetail()
        } catch {
            if !Task.isCancelled {
                errorMessage = "Failed to vote: \(error.localizedDescription)"
            }
        }
    }
    
    func addComment(body: String) async {
        guard !body.isEmpty else { return }
        
        isSubmittingComment = true
        errorMessage = nil
        
        do {
            _ = try await client.addComment(to: ideaId, body: body)
            await loadDetail()
        } catch {
            if !Task.isCancelled {
                errorMessage = "Failed to add comment: \(error.localizedDescription)"
            }
        }
        
        isSubmittingComment = false
    }
}