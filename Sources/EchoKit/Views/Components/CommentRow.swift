import SwiftUI

struct CommentRow: View {
    let comment: EchoKitClient.Comment
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.title2)
                .foregroundColor(.gray)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(comment.createdBy)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    if let createdAt = comment.createdAt {
                        Text("•")
                            .foregroundColor(.secondary)
                        Text(createdAt, style: .relative)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Text(comment.body)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .background(Color(uiColor: .secondarySystemBackground))
        .cornerRadius(12)
    }
}