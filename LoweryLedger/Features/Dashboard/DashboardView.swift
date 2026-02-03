import SwiftUI
import Charts

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Net Worth Forecast
                    NetWorthChartView(data: viewModel.forecastData)
                        .frame(height: 250)
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(radius: 2)
                    
                    // Quick Stats
                    HStack(spacing: 16) {
                        StatCard(
                            title: "This Month",
                            value: viewModel.monthSpending,
                            subtitle: "spent",
                            color: .red
                        )
                        
                        StatCard(
                            title: "Upcoming",
                            value: viewModel.upcomingBills,
                            subtitle: "in bills",
                            color: .orange
                        )
                        
                        StatCard(
                            title: "Net",
                            value: viewModel.netThisMonth,
                            subtitle: "this month",
                            color: viewModel.netThisMonth >= 0 ? .green : .red
                        )
                    }
                    .padding(.horizontal)
                    
                    // Recent Transactions
                    RecentTransactionsCard(transactions: viewModel.recentTransactions)
                        .padding(.horizontal)
                    
                    // Budget Gauges
                    BudgetGaugesView(budgets: viewModel.budgetGauges)
                        .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("LoweryLedger")
            .refreshable {
                await viewModel.refresh()
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: Double
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value, format: .currency(code: "USD"))
                .font(.title3.bold())
                .foregroundColor(color)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct NetWorthChartView: View {
    let data: [ForecastPoint]
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Net Worth Forecast")
                .font(.headline)
            
            if data.isEmpty {
                ContentUnavailableView("No Data", systemImage: "chart.line.uptrend.xyaxis")
            } else {
                Chart(data) { point in
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Balance", point.balance)
                    )
                    .foregroundStyle(.blue.gradient)
                    
                    AreaMark(
                        x: .value("Date", point.date),
                        y: .value("Balance", point.balance)
                    )
                    .foregroundStyle(.blue.opacity(0.1))
                }
                .chartYAxis {
                    AxisMarks(format: .currency(code: "USD"))
                }
            }
        }
    }
}

struct RecentTransactionsCard: View {
    let transactions: [Transaction]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Transactions")
                    .font(.headline)
                Spacer()
                NavigationLink("See All") {
                    TransactionsView()
                }
                .font(.caption)
            }
            
            if transactions.isEmpty {
                Text("No recent transactions")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(transactions.prefix(5)) { transaction in
                    TransactionRow(transaction: transaction)
                    if transaction.id != transactions.prefix(5).last?.id {
                        Divider()
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

#Preview {
    DashboardView()
}
