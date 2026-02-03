import SwiftUI
import Charts

struct SpendingView: View {
    @StateObject private var viewModel = SpendingViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Budget Gauges
                    BudgetGaugesView(budgets: viewModel.budgetGauges)
                    
                    // Category Breakdown Chart
                    CategoryBreakdownChart(data: viewModel.categorySpending)
                        .frame(height: 300)
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(radius: 2)
                }
                .padding()
            }
            .navigationTitle("Spending")
            .refreshable {
                await viewModel.refresh()
            }
        }
    }
}

struct BudgetGaugesView: View {
    let budgets: [BudgetGauge]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Budget Status")
                .font(.headline)
            
            if budgets.isEmpty {
                Text("No budget categories set up")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(budgets) { budget in
                    BudgetGaugeRow(budget: budget)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct BudgetGaugeRow: View {
    let budget: BudgetGauge
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(budget.categoryName)
                    .font(.subheadline)
                
                Spacer()
                
                Text("\(budget.spent, format: .currency(code: "USD")) / \(budget.budgeted, format: .currency(code: "USD"))")
                    .font(.caption.monospacedDigit())
                    .foregroundColor(.secondary)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.systemGray5))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(gaugeColor)
                        .frame(width: geo.size.width * budget.percentUsed, height: 8)
                }
            }
            .frame(height: 8)
        }
    }
    
    private var gaugeColor: Color {
        if budget.isOverBudget {
            return .red
        } else if budget.percentUsed > 0.8 {
            return .orange
        } else {
            return .green
        }
    }
}

struct CategoryBreakdownChart: View {
    let data: [CategorySpending]
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Spending by Category")
                .font(.headline)
            
            if data.isEmpty {
                ContentUnavailableView("No spending data", systemImage: "chart.pie")
            } else {
                Chart(data) { item in
                    SectorMark(
                        angle: .value("Amount", item.amount),
                        innerRadius: .ratio(0.5),
                        angularInset: 1
                    )
                    .foregroundStyle(by: .value("Category", item.categoryName))
                    .cornerRadius(4)
                }
                .chartLegend(position: .bottom, spacing: 10)
            }
        }
    }
}

struct CategorySpending: Identifiable {
    var id: String { categoryName }
    let categoryName: String
    let amount: Double
}

@MainActor
class SpendingViewModel: ObservableObject {
    @Published var budgetGauges: [BudgetGauge] = []
    @Published var categorySpending: [CategorySpending] = []
    @Published var isLoading = false
    
    private let apiClient = APIClient.shared
    
    init() {
        Task { await refresh() }
    }
    
    func refresh() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            budgetGauges = try await apiClient.fetchBudgetGauges()
            
            // Convert gauges to category spending for chart
            categorySpending = budgetGauges.map { gauge in
                CategorySpending(categoryName: gauge.categoryName, amount: gauge.spent)
            }
        } catch {
            print("Error: \(error)")
        }
    }
}

#Preview {
    SpendingView()
}
