import Foundation

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var forecastData: [ForecastPoint] = []
    @Published var monthSpending: Double = 0
    @Published var upcomingBills: Double = 0
    @Published var netThisMonth: Double = 0
    @Published var recentTransactions: [Transaction] = []
    @Published var budgetGauges: [BudgetGauge] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    private let apiClient = APIClient.shared
    
    init() {
        Task {
            await refresh()
        }
    }
    
    func refresh() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            async let forecast = apiClient.fetchForecast()
            async let transactions = apiClient.fetchRecentTransactions()
            async let gauges = apiClient.fetchBudgetGauges()
            
            self.forecastData = try await forecast
            self.recentTransactions = try await transactions
            self.budgetGauges = try await gauges
            
            calculateStats()
        } catch {
            self.error = error
        }
    }
    
    private func calculateStats() {
        // Calculate from forecast and transactions
        let now = Date()
        let startOfMonth = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: now))!
        
        monthSpending = recentTransactions
            .filter { $0.date >= startOfMonth && $0.amount < 0 }
            .reduce(0) { $0 + abs($1.amount) }
        
        // Upcoming bills from forecast
        upcomingBills = forecastData
            .filter { $0.date > now && $0.date <= Calendar.current.date(byAdding: .day, value: 7, to: now)! }
            .reduce(0) { $0 + abs(min(0, $1.plannedAmount)) }
        
        netThisMonth = recentTransactions
            .filter { $0.date >= startOfMonth }
            .reduce(0) { $0 + $1.amount }
    }
}
