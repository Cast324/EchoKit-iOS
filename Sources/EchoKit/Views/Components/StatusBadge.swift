import SwiftUI

struct StatusBadge: View {
    let status: EchoKitClient.IdeaStatus
    
    var body: some View {
        Text(status.displayName)
            .font(.caption2)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .foregroundColor(.white)
            .cornerRadius(6)
    }
    
    var backgroundColor: Color {
        switch status {
        case .pending:
            return .blue
        case .inProgress:
            return .orange
        case .completed:
            return .green
        }
    }
}