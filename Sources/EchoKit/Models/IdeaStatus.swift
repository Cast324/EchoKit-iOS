import Foundation

extension EchoKitClient {
    public enum IdeaStatus: String, Codable, CaseIterable, Sendable {
        case pending = "pending"
        case inProgress = "in-progress"
        case completed = "completed"
        
        public var displayName: String {
            switch self {
            case .pending: return "Pending"
            case .inProgress: return "In Progress"
            case .completed: return "Completed"
            }
        }
    }
}