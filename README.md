# EchoKit iOS SDK

The official iOS SDK for [EchoKit](https://www.echokit.app) - a powerful feedback and feature request platform for your iOS apps.

A feature request and feedback management library for iOS. EchoKit provides drop-in UI components for collecting user ideas, votes, and comments.

## Requirements

- iOS 17.0+
- Swift 5.9+
- Xcode 15.0+

## Installation

### Swift Package Manager

Add EchoKit to your project using Xcode:

1. In Xcode, select **File** → **Add Package Dependencies...**
2. Enter the repository URL: `https://github.com/yourusername/EchoKit-iOS.git`
3. Select the version you want to use

Or add it to your `Package.swift`:

swift
dependencies: [
.package(url: "https://github.com/yourusername/EchoKit-iOS.git", from: "1.0.0")
]

```swift
import EchoKit

let client = EchoKitClient(
    apiKey: "your-api-key",
    userEmail: "user@example.com",  // Optional
    userName: "John Doe"            // Optional
)
```

## Start Using EchoKit

### Display built in UI

```swift
var body: some View {
        IdeasListView(client: client)
    }
```

### Custom Implementation 

Submit a Feature Request

```swift
do {
    let idea = try await client.createIdea(
        title: "Add dark mode support",
        body: "Would love to see a dark mode option in the app"
    )
    print("Idea created with ID: \(idea.id)")
} catch {
    print("Error creating idea: \(error)")
}
```

Get All Ideas

```swift
do {
    let ideas = try await client.getIdeas()
    for idea in ideas {
        print("\(idea.title) - \(idea.voteCount) votes")
    }
} catch {
    print("Error fetching ideas: \(error)")
}
```

Filter Ideas by Status

```swift
// Get only ideas that are "in progress"
let inProgressIdeas = try await client.getIdeas(status: .inProgress)

// Get only approved ideas
let approvedIdeas = try await client.getIdeas(onlyApproved: true)
```

Vote on an Idea

```swift
do {
    try await client.vote(on: ideaId)
    print("Vote registered successfully")
} catch {
    print("Error voting: \(error)")
}
```

Get Idea Details with Comments

```swift
do {
    let detail = try await client.getIdeaDetail(ideaId: ideaId)
    print("\(detail.title)")
    print("Comments: \(detail.comments.count)")
    
    for comment in detail.comments {
        print("- \(comment.body)")
    }
} catch {
    print("Error fetching details: \(error)")
}
```

Add a Comment

```swift
do {
    let comment = try await client.addComment(
        to: ideaId,
        body: "Great idea! I'd love to see this implemented."
    )
    print("Comment added: \(comment.id)")
} catch {
    print("Error adding comment: \(error)")
}
```

API Reference

EchoKitClient

The main client for interacting with the EchoKit API.

Initialization

```swift
init(apiKey: String, userEmail: String? = nil, userName: String? = nil)
```

  - apiKey: Your EchoKit API key (required)
  - userEmail: Optional user email for attribution
  - userName: Optional user name for attribution

Methods

createIdea(title:body:)

Create a new feature request or idea.

```swift
func createIdea(title: String, body: String?) async throws -> Idea
```

getIdeas(status:onlyApproved:)

Fetch a list of ideas with optional filtering.

```swift
func getIdeas(status: IdeaStatus? = nil, onlyApproved: Bool = false) async throws -> [Idea]
```

getIdeaDetail(ideaId:)

Get detailed information about a specific idea, including comments.

```swift
func getIdeaDetail(ideaId: UUID) async throws -> IdeaDetail
```

vote(on:)

Vote on an idea.

```swift
func vote(on ideaId: UUID) async throws
```

addComment(to:body:)

Add a comment to an idea.

```swift
func addComment(to ideaId: UUID, body: String) async throws -> Comment
```

Models

Idea

```swift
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
```

IdeaDetail

Extended idea information including comments.

```swift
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
```

IdeaStatus

```swift
public enum IdeaStatus: String, Codable {
    case open
    case underReview = "under_review"
    case planned
    case inProgress = "in_progress"
    case completed
    case closed
}
```

IdeaCategory

```swift
public enum IdeaCategory: String, Codable {
    case feature
    case improvement
    case bug
    case other
}
```

Comment

```swift
public struct Comment: Codable, Identifiable {
    public let id: UUID
    public let body: String
    public let createdBy: String
    public let createdAt: Date?
}
```

User Identification

EchoKit automatically generates and persists a unique user ID using UserDefaults. This ensures that:

  - Users can see which ideas they've voted on
  - Vote tracking works across app sessions
  - You can optionally provide userEmail and userName for better user attribution

Error Handling

All API methods throw errors. Handle them appropriately:

```swift
do {
    let ideas = try await client.getIdeas()
    // Handle success
} catch EchoKitClient.EchoKitError.requestFailed {
    // Handle network or API errors
} catch EchoKitClient.EchoKitError.cancelled {
    // Handle cancelled requests
} catch {
    // Handle other errors
}
```

SwiftUI Integration

EchoKit works seamlessly with SwiftUI views and view models. The SDK includes pre-built SwiftUI components that you can use or customize.
