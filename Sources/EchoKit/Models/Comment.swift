import Foundation

extension EchoKitClient {
    public struct Comment: Codable, Identifiable {
        public let id: UUID
        public let body: String
        public let createdBy: String
        public let createdAt: Date?
    }
}