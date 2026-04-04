import Foundation

// MARK: - Result types

public struct PhoneResult: Codable, Sendable {
    public let id: String
    public let number: String?
    public let country: String?
    public let qualification: String?
    public let status: String?
    public let message: String?
    public let creditsUsed: Int?

    enum CodingKeys: String, CodingKey {
        case id, number, country, qualification, status, message
        case creditsUsed = "credits_used"
    }
}

public struct BulkPhoneResult: Codable, Sendable {
    public let batchId: String
    public let total: Int
    public let status: String
    public let creditsUsed: Int?

    enum CodingKeys: String, CodingKey {
        case total, status
        case batchId = "batch_id"
        case creditsUsed = "credits_used"
    }
}

public struct BulkPhoneResults: Codable, Sendable {
    public let batchId: String
    public let status: String
    public let total: Int
    public let completed: Int?
    public let creditsUsed: Int?
    public let results: [PhoneResult]?

    enum CodingKeys: String, CodingKey {
        case status, total, completed, results
        case batchId = "batch_id"
        case creditsUsed = "credits_used"
    }
}

// MARK: - Bulk search entry

public struct BulkSearch: Sendable {
    public let linkedinUrl: String?
    public let firstName: String?
    public let lastName: String?
    public let companyDomain: String?
    public let companyName: String?
    public let custom: String?

    public init(
        linkedinUrl: String? = nil,
        firstName: String? = nil,
        lastName: String? = nil,
        companyDomain: String? = nil,
        companyName: String? = nil,
        custom: String? = nil
    ) {
        self.linkedinUrl = linkedinUrl
        self.firstName = firstName
        self.lastName = lastName
        self.companyDomain = companyDomain
        self.companyName = companyName
        self.custom = custom
    }
}

// MARK: - Error

public struct PhoneFinderError: Error, LocalizedError {
    public let statusCode: Int
    public let message: String

    public var errorDescription: String? { message }
}

// MARK: - PhoneFinder

public struct PhoneFinder: Sendable {
    private static let baseURL = "https://api.enrow.io"

    // MARK: - Single

    /// Start a phone search. Returns a search ID you can poll with `getResult`.
    public static func find(
        apiKey: String,
        linkedinUrl: String? = nil,
        firstName: String? = nil,
        lastName: String? = nil,
        companyDomain: String? = nil,
        companyName: String? = nil,
        custom: String? = nil,
        webhook: String? = nil
    ) async throws -> PhoneResult {
        var body: [String: Any] = [:]
        if let linkedinUrl { body["linkedin_url"] = linkedinUrl }
        if let firstName { body["first_name"] = firstName }
        if let lastName { body["last_name"] = lastName }
        if let companyDomain { body["company_domain"] = companyDomain }
        if let companyName { body["company_name"] = companyName }
        if let custom { body["custom"] = custom }

        if let webhook {
            body["settings"] = ["webhook": webhook]
        }

        return try await post(apiKey: apiKey, path: "/phone/single", body: body)
    }

    /// Retrieve the result of a previous single search by ID.
    public static func getResult(
        apiKey: String,
        id: String
    ) async throws -> PhoneResult {
        try await get(apiKey: apiKey, path: "/phone/single?id=\(id)")
    }

    // MARK: - Bulk

    /// Start a bulk phone search (up to 5,000 per batch).
    public static func findBulk(
        apiKey: String,
        searches: [BulkSearch],
        webhook: String? = nil
    ) async throws -> BulkPhoneResult {
        let mapped: [[String: Any]] = searches.map { s in
            var entry: [String: Any] = [:]
            if let u = s.linkedinUrl { entry["linkedin_url"] = u }
            if let f = s.firstName { entry["first_name"] = f }
            if let l = s.lastName { entry["last_name"] = l }
            if let d = s.companyDomain { entry["company_domain"] = d }
            if let n = s.companyName { entry["company_name"] = n }
            if let c = s.custom { entry["custom"] = c }
            return entry
        }

        var body: [String: Any] = ["searches": mapped]

        if let webhook {
            body["settings"] = ["webhook": webhook]
        }

        return try await post(apiKey: apiKey, path: "/phone/bulk", body: body)
    }

    /// Retrieve the results of a previous bulk search by batch ID.
    public static func getBulkResults(
        apiKey: String,
        id: String
    ) async throws -> BulkPhoneResults {
        try await get(apiKey: apiKey, path: "/phone/bulk?id=\(id)")
    }

    // MARK: - Networking

    private static func get<T: Decodable>(apiKey: String, path: String) async throws -> T {
        try await request(apiKey: apiKey, method: "GET", path: path, body: nil)
    }

    private static func post<T: Decodable>(apiKey: String, path: String, body: [String: Any]) async throws -> T {
        let data = try JSONSerialization.data(withJSONObject: body)
        return try await request(apiKey: apiKey, method: "POST", path: path, body: data)
    }

    private static func request<T: Decodable>(
        apiKey: String,
        method: String,
        path: String,
        body: Data?
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw PhoneFinderError(statusCode: 0, message: "Invalid URL: \(path)")
        }

        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: req)

        guard let http = response as? HTTPURLResponse else {
            throw PhoneFinderError(statusCode: 0, message: "Invalid response")
        }

        if !(200...299).contains(http.statusCode) {
            let errorMessage: String
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let msg = json["message"] as? String {
                errorMessage = msg
            } else {
                errorMessage = "API error \(http.statusCode)"
            }
            throw PhoneFinderError(statusCode: http.statusCode, message: errorMessage)
        }

        let decoder = JSONDecoder()
        return try decoder.decode(T.self, from: data)
    }
}
