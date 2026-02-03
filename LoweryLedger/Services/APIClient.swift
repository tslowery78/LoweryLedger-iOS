import Foundation

class APIClient {
    static let shared = APIClient()
    
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    
    private init() {
        // TODO: Move to Config
        self.baseURL = URL(string: "https://lowery-ledger.vercel.app/api")!
        self.session = URLSession.shared
        
        self.decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }
    
    // MARK: - Plans
    
    func fetchPlans(fiscalYear: Int? = nil) async throws -> [Plan] {
        var components = URLComponents(url: baseURL.appendingPathComponent("plans"), resolvingAgainstBaseURL: true)!
        if let year = fiscalYear {
            components.queryItems = [URLQueryItem(name: "fiscalYear", value: String(year))]
        }
        
        let (data, _) = try await session.data(from: components.url!)
        let response = try decoder.decode(PlansResponse.self, from: data)
        return response.plans
    }
    
    func createPlan(_ plan: Plan) async throws -> Plan {
        var request = URLRequest(url: baseURL.appendingPathComponent("plans"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(plan)
        
        let (data, _) = try await session.data(for: request)
        return try decoder.decode(Plan.self, from: data)
    }
    
    // MARK: - Transactions
    
    func fetchTransactions(limit: Int = 50, offset: Int = 0) async throws -> [Transaction] {
        var components = URLComponents(url: baseURL.appendingPathComponent("transactions"), resolvingAgainstBaseURL: true)!
        components.queryItems = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "offset", value: String(offset))
        ]
        
        let (data, _) = try await session.data(from: components.url!)
        let response = try decoder.decode(TransactionsResponse.self, from: data)
        return response.transactions
    }
    
    func fetchRecentTransactions() async throws -> [Transaction] {
        try await fetchTransactions(limit: 10, offset: 0)
    }
    
    // MARK: - Categories
    
    func fetchCategories() async throws -> [Category] {
        let (data, _) = try await session.data(from: baseURL.appendingPathComponent("categories"))
        let response = try decoder.decode(CategoriesResponse.self, from: data)
        return response.categories
    }
    
    // MARK: - Forecast
    
    func fetchForecast() async throws -> [ForecastPoint] {
        let (data, _) = try await session.data(from: baseURL.appendingPathComponent("forecast"))
        let response = try decoder.decode(ForecastResponse.self, from: data)
        return response.forecast
    }
    
    // MARK: - Analytics
    
    func fetchBudgetGauges() async throws -> [BudgetGauge] {
        let (data, _) = try await session.data(from: baseURL.appendingPathComponent("analytics/buckets"))
        let response = try decoder.decode(BudgetGaugesResponse.self, from: data)
        return response.gauges
    }
    
    // MARK: - Bank Sync
    
    func triggerBankSync() async throws {
        var request = URLRequest(url: baseURL.appendingPathComponent("bank-sync/sync"))
        request.httpMethod = "POST"
        
        let (_, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.syncFailed
        }
    }
    
    // MARK: - Reconciliation
    
    func reconcile(transactionId: String, planId: String, amount: Double) async throws {
        var request = URLRequest(url: baseURL.appendingPathComponent("reconcile"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "transactionId": transactionId,
            "planId": planId,
            "amount": amount
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (_, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.reconcileFailed
        }
    }
}

enum APIError: Error {
    case syncFailed
    case reconcileFailed
    case invalidResponse
    case unauthorized
}
