import SwiftUI

struct TransactionsView: View {
    @StateObject private var viewModel = TransactionsViewModel()
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.transactions) { transaction in
                    TransactionRow(transaction: transaction)
                }
                
                if viewModel.hasMore {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .onAppear {
                            Task { await viewModel.loadMore() }
                        }
                }
            }
            .navigationTitle("Transactions")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button(action: { viewModel.triggerSync() }) {
                            Label("Sync Bank", systemImage: "arrow.triangle.2.circlepath")
                        }
                        
                        Button(action: { viewModel.showAddTransaction = true }) {
                            Label("Add Manual", systemImage: "plus")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
            .sheet(isPresented: $viewModel.showAddTransaction) {
                AddTransactionView()
            }
        }
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    
    var body: some View {
        HStack {
            // Status indicator
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.description)
                    .font(.body)
                    .lineLimit(1)
                
                HStack {
                    Text(transaction.date, format: .dateTime.month().day())
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let category = transaction.categoryName {
                        Text("• \(category)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            Text(transaction.amount, format: .currency(code: "USD"))
                .font(.body.monospacedDigit())
                .foregroundColor(transaction.amount >= 0 ? .green : .primary)
        }
        .padding(.vertical, 4)
    }
    
    private var statusColor: Color {
        switch transaction.status {
        case .reconciled: return .green
        case .partial: return .yellow
        case .pending: return .gray
        case .ignored: return .secondary
        }
    }
}

@MainActor
class TransactionsViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var hasMore = true
    @Published var showAddTransaction = false
    @Published var isLoading = false
    
    private let apiClient = APIClient.shared
    private var offset = 0
    private let limit = 50
    
    init() {
        Task { await refresh() }
    }
    
    func refresh() async {
        offset = 0
        hasMore = true
        
        do {
            transactions = try await apiClient.fetchTransactions(limit: limit, offset: 0)
            offset = transactions.count
            hasMore = transactions.count == limit
        } catch {
            print("Error: \(error)")
        }
    }
    
    func loadMore() async {
        guard hasMore, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            let more = try await apiClient.fetchTransactions(limit: limit, offset: offset)
            transactions.append(contentsOf: more)
            offset += more.count
            hasMore = more.count == limit
        } catch {
            print("Error: \(error)")
        }
    }
    
    func triggerSync() {
        Task {
            do {
                try await apiClient.triggerBankSync()
                await refresh()
            } catch {
                print("Sync error: \(error)")
            }
        }
    }
}

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var description = ""
    @State private var amount = ""
    @State private var date = Date()
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Description", text: $description)
                TextField("Amount", text: $amount)
                    .keyboardType(.decimalPad)
                DatePicker("Date", selection: $date, displayedComponents: .date)
            }
            .navigationTitle("Add Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { dismiss() }
                        .disabled(description.isEmpty || amount.isEmpty)
                }
            }
        }
    }
}

#Preview {
    TransactionsView()
}
