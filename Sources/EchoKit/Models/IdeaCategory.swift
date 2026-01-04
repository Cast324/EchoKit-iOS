import Foundation
import SwiftUI

extension EchoKitClient {
    public enum IdeaCategory: String, Codable, CaseIterable {
        case newIdea = "new-idea"
        case feature = "feature"
        case enhancement = "enhancement"
        case integration = "integration"
        case uiUx = "ui-ux"
        
        public var displayName: String {
            switch self {
            case .newIdea: return "New Idea"
            case .feature: return "Feature"
            case .enhancement: return "Enhancement"
            case .integration: return "Integration"
            case .uiUx: return "UI/UX"
            }
        }
        
        public var icon: String {
            switch self {
            case .newIdea: return "lightbulb"
            case .feature: return "star"
            case .enhancement: return "arrow.up.circle"
            case .integration: return "puzzlepiece"
            case .uiUx: return "paintbrush"
            }
        }
        
        public var color: Color {
            switch self {
            case .newIdea: return .gray
            case .feature: return .purple
            case .enhancement: return .indigo
            case .integration: return .pink
            case .uiUx: return .cyan
            }
        }
    }
}