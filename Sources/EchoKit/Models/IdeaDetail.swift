import Foundation

extension EchoKitClient {
    public struct IdeaDetail: Codable {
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
        public let comments: [Comment]
        public let userHasVoted: Bool
    }
}