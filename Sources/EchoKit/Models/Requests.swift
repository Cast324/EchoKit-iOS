import Foundation

extension EchoKitClient {
    struct CreateIdeaRequest: Codable {
        let title: String
        let body: String?
        let userId: String
        let userEmail: String?
        let userName: String?
    }
    
    struct CreateVoteRequest: Codable {
        let ideaId: UUID
        let userId: String
        let userEmail: String?
        let userName: String?
        let voteType: String
    }
    
    struct CreateCommentRequest: Codable {
        let ideaId: UUID
        let body: String
        let userId: String
        let userEmail: String?
        let userName: String?
    }
}