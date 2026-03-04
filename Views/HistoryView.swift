import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var appState: AppState

    var hasHistory: Bool {
        appState.flats.contains { flat in
            !flat.history.isEmpty
        }
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            if !hasHistory {
                emptyState
            } else {
                historyList
            }
        }
        .navigationTitle("History")
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 52))
                .foregroundStyle(.tertiary)
            Text("No History Yet")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.secondary)
            Text("Generated bills will appear here\nonce you save them.")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    // MARK: - History List

    private var historyList: some View {
        ScrollView {
            VStack(spacing: 28) {
                ForEach(appState.flats) { flat in
                    if !flat.history.isEmpty {
                        flatSection(flat)
                    }
                }
            }
            .padding(.vertical)
        }
    }

    // MARK: - Flat Section

    @ViewBuilder
    private func flatSection(_ flat: Flat) -> some View {
        let count = flat.history.count
        let label = count == 1 ? "bill" : "bills"

        VStack(alignment: .leading, spacing: 12) {
            flatHeader(name: flat.name, count: count, label: label)

            VStack(spacing: 10) {
                ForEach(Array(flat.history.enumerated()), id: \.element.id) { index, bill in
                    NavigationLink {
                        BillHistoryDetailView(flat: flat, bill: bill)
                    } label: {
                        billRow(bill: bill, isLatest: index == 0)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Flat Header

    private func flatHeader(name: String, count: Int, label: String) -> some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.12))
                    .frame(width: 36, height: 36)
                Text(String(name.prefix(1)).uppercased())
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.blue)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.headline)
                Text(String(count) + " " + label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Bill Row

    private func billRow(bill: BillSnapshot, isLatest: Bool) -> some View {
        HStack(spacing: 14) {
            dateBadge(date: bill.date)

            VStack(alignment: .leading, spacing: 4) {
                Text("₹" + String(format: "%.2f", bill.totalBill))
                    .font(.body.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.primary)

                Text(bill.date.formattedShort())
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            if isLatest {
                Text("Latest")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.1), in: Capsule())
            }

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
    }

    // MARK: - Date Badge

    private func dateBadge(date: Date) -> some View {
        VStack(spacing: 2) {
            Text(dayString(from: date))
                .font(.title3.weight(.bold).monospacedDigit())
                .foregroundStyle(.blue)
            Text(monthShort(from: date))
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.blue.opacity(0.7))
        }
        .frame(width: 48, height: 48)
        .background(Color.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Helpers

    private func dayString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd"
        return formatter.string(from: date)
    }

    private func monthShort(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter.string(from: date).uppercased()
    }
}
