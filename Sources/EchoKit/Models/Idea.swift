import Foundation

extension EchoKitClient {
    public struct Idea: Codable, Identifiable {
        public let id: UUID
        public let title: String
        public let body: String?
        public let status: IdeaStatus
        public let category: IdeaCategory
        public let isApproved: Bool
        public let voteCount: Int
        public let commentCount: Int
        public let createdBy: String
        public let createdAt: Date?
        public let userHasVoted: Bool
    }
}