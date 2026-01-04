import SwiftUI

struct IdeaRow: View {
    let idea: EchoKitClient.Idea
    let onVote: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(idea.title)
                    .font(.headline)
                Spacer()
                CategoryBadge(category: idea.category)
                StatusBadge(status: idea.status)
                if idea.isApproved {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.caption)
                }
            }
            
            if let body = idea.body, !body.isEmpty {
                Text(body)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            HStack(spacing: 16) {
                Button {
                    onVote()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: idea.userHasVoted ? "arrow.up.circle.fill" : "arrow.up.circle")
                            .font(.title3)
                        Text("\(idea.voteCount)")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                }
                .buttonStyle(.borderless)
                .foregroundColor(idea.userHasVoted ? .blue : .gray)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "bubble.left.fill")
                        .font(.caption)
                    Text("\(idea.commentCount)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .foregroundColor(.secondary)
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}