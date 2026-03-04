import SwiftUI

struct BillDisplayView: View {
    @EnvironmentObject var appState: AppState
    let flat: Flat
    let commonSplit: Double

    var bills: [PersonBill] {
        appState.generateBill(
            for: flat,
            commonSplit: commonSplit
        )
    }

    var totalAmount: Double {
        bills.reduce(0) { $0 + $1.commonSplit + $1.baseShare + $1.roomShare }
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {

                    // MARK: - Summary Header
                    VStack(spacing: 8) {
                        Text("Total Bill")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white.opacity(0.8))

                        Text("₹\(totalAmount.rounded2())")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        HStack(spacing: 16) {
                            summaryPill(
                                icon: "person.3.fill",
                                label: "\(bills.count) people"
                            )
                            summaryPill(
                                icon: "door.left.hand.open",
                                label: "\(flat.rooms.count) rooms"
                            )
                        }
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
                    .padding(.horizontal, 20)
                    .background(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 24, style: .continuous)
                    )
                    .shadow(color: .blue.opacity(0.3), radius: 16, x: 0, y: 8)
                    .padding(.horizontal)

                    // MARK: - Room Breakdown
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Room Breakdown")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 4)

                        VStack(spacing: 14) {
                            ForEach(flat.rooms) { room in
                                roomBillCard(room)
                            }
                        }
                    }
                    .padding(.horizontal)

                    // MARK: - Save Button
                    Button(action: {
                        appState.saveBill(flat: flat, split: bills)
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.down.fill")
                            Text("Save Bill")
                                .font(.body.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .foregroundStyle(.white)
                        .background(
                            LinearGradient(
                                colors: [.green, .green.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                        )
                        .shadow(color: .green.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Bill Split")
    }

    // MARK: - Room Bill Card

    @ViewBuilder
    private func roomBillCard(_ room: Room) -> some View {
        let roomBills = bills.filter { room.roommates.contains($0.person) }
        let roomTotal = roomBills.reduce(0) { $0 + $1.commonSplit + $1.baseShare + $1.roomShare }

        VStack(spacing: 0) {
            // Room Header
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.blue.opacity(0.12))
                        .frame(width: 40, height: 40)
                    Image(systemName: "bed.double.fill")
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(room.name)
                        .font(.body.weight(.semibold))
                    Text("\(roomBills.count) roommate\(roomBills.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("₹\(roomTotal.rounded2())")
                        .font(.subheadline.weight(.bold).monospacedDigit())
                        .foregroundStyle(.blue)
                    Text("total")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(16)

            if !roomBills.isEmpty {
                Divider()
                    .padding(.horizontal, 16)

                // Person Rows
                VStack(spacing: 0) {
                    ForEach(Array(roomBills.enumerated()), id: \.element.id) { index, bill in
                        let personTotal = bill.commonSplit + bill.baseShare + bill.roomShare

                        VStack(spacing: 10) {
                            // Person name + total
                            HStack {
                                ZStack {
                                    Circle()
                                        .fill(personColor(index).opacity(0.15))
                                        .frame(width: 32, height: 32)
                                    Text(bill.person.name.prefix(1).uppercased())
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(personColor(index))
                                }

                                Text(bill.person.name)
                                    .font(.subheadline.weight(.medium))

                                Spacer()

                                Text("₹\(personTotal.rounded2())")
                                    .font(.subheadline.weight(.bold).monospacedDigit())
                            }

                            // Breakdown chips
                            HStack(spacing: 8) {
                                breakdownChip(
                                    label: "Common",
                                    amount: bill.commonSplit,
                                    color: .orange
                                )
                                
                                breakdownChip(
                                    label: "Room",
                                    amount: bill.roomShare,
                                    color: .teal
                                )
                                Spacer()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)

                        if index < roomBills.count - 1 {
                            Divider()
                                .padding(.horizontal, 24)
                        }
                    }
                }
            }
        }
        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 3)
    }

    // MARK: - Components

    @ViewBuilder
    private func summaryPill(icon: String, label: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption2)
            Text(label)
                .font(.caption.weight(.medium))
        }
        .foregroundStyle(.white.opacity(0.9))
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.white.opacity(0.2), in: Capsule())
    }

    @ViewBuilder
    private func breakdownChip(label: String, amount: Double, color: Color) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            Text("\(label): ₹\(amount.rounded2())")
                .font(.caption2.weight(.medium).monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.08), in: Capsule())
    }

    private func personColor(_ index: Int) -> Color {
        let colors: [Color] = [.blue, .purple, .orange, .teal, .pink, .green, .indigo, .red]
        return colors[index % colors.count]
    }
}
