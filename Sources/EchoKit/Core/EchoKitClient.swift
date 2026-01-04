import Foundation

public final class EchoKitClient: Sendable {
    private let baseURL: String
    private let apiKey: String
    private let userId: String
    private let userEmail: String?
    private let userName: String?
    
    public init(apiKey: String, userEmail: String? = nil, userName: String? = nil) {
        self.baseURL = "https://www.echokit.app"
        self.apiKey = apiKey
        self.userId = Self.getOrCreateUserId()
        self.userEmail = userEmail
        self.userName = userName
    }
    
    private static func getOrCreateUserId() -> String {
        let key = "EchoKitUserId"
        
        if let existingId = UserDefaults.standard.string(forKey: key) {
            return existingId
        }
        
        let newId = UUID().uuidString
        UserDefaults.standard.set(newId, forKey: key)
        return newId
    }
    
    public func createIdea(title: String, body: String?) async throws -> Idea {
        let request = CreateIdeaRequest(
            title: title,
            body: body,
            userId: userId,
            userEmail: userEmail,
            userName: userName
        )
        
        return try await post(endpoint: "/api/ideas", body: request)
    }
    
    public func getIdeas(status: IdeaStatus? = nil, onlyApproved: Bool = false) async throws -> [Idea] {
        var components = URLComponents(string: "\(baseURL)/api/ideas")!
        var queryItems: [URLQueryItem] = []
        
        if let status = status {
            queryItems.append(URLQueryItem(name: "status", value: status.rawValue))
        }
        if onlyApproved {
            queryItems.append(URLQueryItem(name: "approved", value: "true"))
        }
        queryItems.append(URLQueryItem(name: "userId", value: userId))
        
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        
        return try await get(url: components.url!)
    }
    
    public func getIdeaDetail(ideaId: UUID) async throws -> IdeaDetail {
        var components = URLComponents(string: "\(baseURL)/api/ideas/\(ideaId.uuidString)")!
        components.queryItems = [URLQueryItem(name: "userId", value: userId)]
        return try await get(url: components.url!)
    }
    
    public func vote(on ideaId: UUID) async throws {
        let request = CreateVoteRequest(
            ideaId: ideaId,
            userId: userId,
            userEmail: userEmail,
            userName: userName,
            voteType: "up"
        )
        
        try await postWithoutResponse(endpoint: "/api/votes", body: request)
    }
    
    public func addComment(to ideaId: UUID, body: String) async throws -> Comment {
        let request = CreateCommentRequest(
            ideaId: ideaId,
            body: body,
            userId: userId,
            userEmail: userEmail,
            userName: userName
        )
        
        return try await post(endpoint: "/api/comments", body: request)
    }
    
    private func get<T: Decodable>(endpoint: String) async throws -> T {
        let url = URL(string: "\(baseURL)\(endpoint)")!
        return try await get(url: url)
    }
    
    private func get<T: Decodable>(url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.timeoutInterval = 10
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw EchoKitError.requestFailed
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw EchoKitError.requestFailed
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(T.self, from: data)
    }
    
    private func post<T: Encodable, R: Decodable>(endpoint: String, body: T) async throws -> R {
        let url = URL(string: "\(baseURL)\(endpoint)")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        request.httpBody = try encoder.encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw EchoKitError.requestFailed
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(R.self, from: data)
    }
    
    private func postWithoutResponse<T: Encodable>(endpoint: String, body: T) async throws {
        let url = URL(string: "\(baseURL)\(endpoint)")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        request.httpBody = try encoder.encode(body)
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw EchoKitError.requestFailed
        }
    }
    
    public enum EchoKitError: Error {
        case requestFailed
        case cancelled
    }
}
