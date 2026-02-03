import Foundation

// MARK: - Transaction

struct Transaction: Identifiable, Codable {
    let id: String
    let description: String
    let amount: Double
    let date: Date
    let categoryId: String?
    let categoryName: String?
    let status: TransactionStatus
    let reconciliations: [Reconciliation]?
    
    enum TransactionStatus: String, Codable {
        case pending
        case reconciled
        case partial
        case ignored
    }
}

struct Reconciliation: Identifiable, Codable {
    let id: String
    let planId: String
    let amount: Double
}

// MARK: - Plan

struct Plan: Identifiable, Codable {
    let id: String
    let description: String
    let amount: Double
    let date: Date
    let categoryId: String
    let categoryName: String?
    let recurrence: Recurrence?
    let reconciledAmount: Double?
    
    var isReconciled: Bool {
        guard let reconciled = reconciledAmount else { return false }
        return abs(reconciled) >= abs(amount)
    }
    
    var remainingAmount: Double {
        amount - (reconciledAmount ?? 0)
    }
}

enum Recurrence: String, Codable {
    case none
    case weekly
    case biweekly
    case monthly
    case quarterly
    case yearly
}

// MARK: - Category

struct Category: Identifiable, Codable {
    let id: String
    let name: String
    let type: CategoryType
    let color: String?
    let monthlyBudget: Double?
    
    enum CategoryType: String, Codable {
        case recurring
        case budget
        case loan
        case income
    }
}

// MARK: - Forecast

struct ForecastPoint: Identifiable, Codable {
    var id: Date { date }
    let date: Date
    let balance: Double
    let plannedAmount: Double
}

// MARK: - Budget Gauge

struct BudgetGauge: Identifiable, Codable {
    let id: String
    let categoryName: String
    let budgeted: Double
    let spent: Double
    let remaining: Double
    
    var percentUsed: Double {
        guard budgeted > 0 else { return 0 }
        return min(1.0, spent / budgeted)
    }
    
    var isOverBudget: Bool {
        spent > budgeted
    }
}

// MARK: - API Responses

struct PlansResponse: Codable {
    let plans: [Plan]
}

struct TransactionsResponse: Codable {
    let transactions: [Transaction]
    let totalCount: Int
}

struct CategoriesResponse: Codable {
    let categories: [Category]
}

struct ForecastResponse: Codable {
    let forecast: [ForecastPoint]
}

struct BudgetGaugesResponse: Codable {
    let gauges: [BudgetGauge]
}
