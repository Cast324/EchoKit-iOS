import SwiftUI

public struct IdeaDetailView: View {
    @StateObject private var viewModel: IdeaDetailViewModel
    @State private var commentText = ""
    @FocusState private var isCommentFieldFocused: Bool
    
    public init(client: EchoKitClient, ideaId: UUID) {
        _viewModel = StateObject(wrappedValue: IdeaDetailViewModel(client: client, ideaId: ideaId))
    }
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let errorMessage = viewModel.errorMessage {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }
                
                if let idea = viewModel.ideaDetail {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            StatusBadge(status: idea.status)
                            if idea.isApproved {
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("Approved")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(.green)
                            }
                            Spacer()
                        }
                        
                        Text(idea.title)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        if let body = idea.body, !body.isEmpty {
                            Text(body)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack(spacing: 4) {
                            Image(systemName: "person.circle.fill")
                                .font(.caption)
                            Text(idea.createdBy)
                                .font(.caption)
                            Text("•")
                                .font(.caption)
                            if let createdAt = idea.createdAt {
                                Text(createdAt, style: .relative)
                                    .font(.caption)
                            }
                        }
                        .foregroundColor(.secondary)
                        
                        HStack(spacing: 20) {
                            Button {
                                Task {
                                    await viewModel.vote()
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: idea.userHasVoted ? "arrow.up.circle.fill" : "arrow.up.circle")
                                        .font(.title2)
                                    Text("\(idea.voteCount)")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(idea.userHasVoted ? Color.blue : Color.gray)
                                .cornerRadius(10)
                            }
                        }
                    }
                    .padding()
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "bubble.left.fill")
                                .foregroundColor(.blue)
                            Text("Comments")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("(\(idea.commentCount))")
                                .font(.title2)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal)
                        
                        VStack(spacing: 0) {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: "person.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.gray)
                                
                                VStack(spacing: 8) {
                                    TextField("Add a comment...", text: $commentText, axis: .vertical)
                                        .lineLimit(3...6)
                                        .textFieldStyle(.plain)
                                        .focused($isCommentFieldFocused)
                                    
                                    if isCommentFieldFocused || !commentText.isEmpty {
                                        HStack {
                                            Spacer()
                                            
                                            Button("Cancel") {
                                                commentText = ""
                                                isCommentFieldFocused = false
                                            }
                                            .buttonStyle(.bordered)
                                            
                                            Button {
                                                Task {
                                                    await viewModel.addComment(body: commentText)
                                                    commentText = ""
                                                    isCommentFieldFocused = false
                                                }
                                            } label: {
                                                if viewModel.isSubmittingComment {
                                                    ProgressView()
                                                        .controlSize(.small)
                                                } else {
                                                    Text("Post")
                                                }
                                            }
                                            .buttonStyle(.borderedProminent)
                                            .disabled(commentText.isEmpty || viewModel.isSubmittingComment)
                                        }
                                    }
                                }
                            }
                            .padding()
                            .background(Color(uiColor: .systemBackground))
                        }
                        .background(Color(uiColor: .secondarySystemBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                        
                        if idea.comments.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "bubble.left")
                                    .font(.system(size: 48))
                                    .foregroundColor(.gray.opacity(0.5))
                                Text("No comments yet")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text("Be the first to share your thoughts!")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            VStack(alignment: .leading, spacing: 16) {
                                ForEach(idea.comments) { comment in
                                    CommentRow(comment: comment)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                } else if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadDetail()
        }
        .refreshable {
            await viewModel.loadDetail()
        }
    }
}