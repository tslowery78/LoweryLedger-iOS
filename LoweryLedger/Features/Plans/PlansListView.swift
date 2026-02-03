import SwiftUI

struct PlansListView: View {
    @StateObject private var viewModel = PlansViewModel()
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.groupedPlans.keys.sorted(), id: \.self) { date in
                    Section(header: Text(date, format: .dateTime.month().day())) {
                        ForEach(viewModel.groupedPlans[date] ?? []) { plan in
                            PlanRow(plan: plan)
                        }
                    }
                }
            }
            .navigationTitle("Plans")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { viewModel.showAddPlan = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
            .sheet(isPresented: $viewModel.showAddPlan) {
                AddPlanView()
            }
        }
    }
}

struct PlanRow: View {
    let plan: Plan
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(plan.description)
                    .font(.body)
                
                if let category = plan.categoryName {
                    Text(category)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(plan.amount, format: .currency(code: "USD"))
                    .font(.body.monospacedDigit())
                    .foregroundColor(plan.amount >= 0 ? .green : .primary)
                
                if plan.isReconciled {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.caption)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

@MainActor
class PlansViewModel: ObservableObject {
    @Published var plans: [Plan] = []
    @Published var groupedPlans: [Date: [Plan]] = [:]
    @Published var showAddPlan = false
    @Published var isLoading = false
    
    private let apiClient = APIClient.shared
    
    init() {
        Task { await refresh() }
    }
    
    func refresh() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            plans = try await apiClient.fetchPlans()
            groupPlans()
        } catch {
            print("Error fetching plans: \(error)")
        }
    }
    
    private func groupPlans() {
        let calendar = Calendar.current
        groupedPlans = Dictionary(grouping: plans) { plan in
            calendar.startOfDay(for: plan.date)
        }
    }
}

struct AddPlanView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var description = ""
    @State private var amount = ""
    @State private var date = Date()
    @State private var recurrence: Recurrence = .none
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Description", text: $description)
                
                TextField("Amount", text: $amount)
                    .keyboardType(.decimalPad)
                
                DatePicker("Date", selection: $date, displayedComponents: .date)
                
                Picker("Recurrence", selection: $recurrence) {
                    Text("One-time").tag(Recurrence.none)
                    Text("Weekly").tag(Recurrence.weekly)
                    Text("Monthly").tag(Recurrence.monthly)
                }
            }
            .navigationTitle("Add Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { 
                        // TODO: Save plan
                        dismiss()
                    }
                    .disabled(description.isEmpty || amount.isEmpty)
                }
            }
        }
    }
}

#Preview {
    PlansListView()
}
