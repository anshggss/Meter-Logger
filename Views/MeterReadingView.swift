import SwiftUI

struct MeterReadingView: View {
    @EnvironmentObject var appState: AppState
    let flat: Flat

    @State private var commonSplit = ""
    @State private var totalBill = ""
    @State private var readings: [UUID: (old: String, current: String)] = [:]
    @State private var navigate = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {

                    // MARK: - Flat Level Inputs
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: "indianrupeesign.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.orange)
                            Text("Bill Details")
                                .font(.title3.weight(.semibold))
                            Spacer()
                        }

                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "banknote.fill")
                                    .foregroundStyle(.secondary)
                                    .frame(width: 24)
                                TextField("Total bill amount", text: $totalBill)
                                    .keyboardType(.decimalPad)
                            }
                            .padding(12)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                            HStack {
                                Image(systemName: "person.3.fill")
                                    .foregroundStyle(.secondary)
                                    .frame(width: 24)
                                TextField("Common split amount", text: $commonSplit)
                                    .keyboardType(.decimalPad)
                            }
                            .padding(12)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(20)
                    .background(.white, in: RoundedRectangle(cornerRadius: 20))
                    .shadow(color: .black.opacity(0.06), radius: 12)
                    .padding(.horizontal)

                    // MARK: - Room Readings
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Room Readings")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        ForEach(flat.rooms) { room in
                            roomCard(room)
                        }
                    }
                    .padding(.horizontal)

                    // MARK: - Generate Bill
                    Button {
                        saveData()
                        navigate = true
                    } label: {
                        Text("Generate Bill")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .foregroundStyle(.white)
                            .background(.green, in: RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal)

                    NavigationLink("", isActive: $navigate) {
                        BillDisplayView(
                            flat: appState.selectedFlat ?? flat,
                            commonSplit: Double(commonSplit) ?? 0
                        )
                    }
                    .hidden()
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Meter Readings")
        .onAppear {
            preloadReadings()
        }
    }

    // MARK: - Room Card

    private func roomCard(_ room: Room) -> some View {
        VStack(spacing: 14) {

            HStack {
                Text(room.name)
                    .font(.body.weight(.semibold))
                Spacer()
                if let usage = calculatedUsage(for: room) {
                    Text("\(Int(usage)) units")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.blue)
                }
            }

            Divider()

            VStack(spacing: 10) {

                // Old Reading (ALWAYS editable)
                HStack {
                    Text("Old")
                        .frame(width: 80, alignment: .leading)

                    TextField("0", text: Binding(
                        get: { readings[room.id]?.old ?? "" },
                        set: { readings[room.id, default: ("", "")].old = $0 }
                    ))
                    .keyboardType(.decimalPad)
                    .padding(10)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
                }

                // Current Reading
                HStack {
                    Text("New")
                        .frame(width: 80, alignment: .leading)

                    TextField("0", text: Binding(
                        get: { readings[room.id]?.current ?? "" },
                        set: { readings[room.id, default: ("", "")].current = $0 }
                    ))
                    .keyboardType(.decimalPad)
                    .padding(10)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.05), radius: 8)
    }

    // MARK: - Helpers

    private func calculatedUsage(for room: Room) -> Double? {
        guard
            let old = Double(readings[room.id]?.old ?? ""),
            let current = Double(readings[room.id]?.current ?? ""),
            current >= old
        else { return nil }

        return current - old
    }

    private func preloadReadings() {
        for room in flat.rooms {
            readings[room.id] = (
                old: room.oldReading != nil ? String(room.oldReading!) : "",
                current: ""
            )
        }
    }

    private func saveData() {
        var updated = flat
        updated.totalBill = Double(totalBill)

        updated.rooms = updated.rooms.map { room in
            var r = room
            let input = readings[room.id]

            r.oldReading = Double(input?.old ?? "")
            r.currentReading = Double(input?.current ?? "")

            return r
        }

        appState.selectedFlat = updated
        appState.updateFlat(updated)
    }
}
