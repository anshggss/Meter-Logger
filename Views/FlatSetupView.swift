import SwiftUI

struct FlatSetupView: View {
    @EnvironmentObject var appState: AppState
    let flat: Flat   // used only for ID

    // 🔴 FIX: always read latest flat from AppState
    private var currentFlat: Flat {
        appState.flats.first { $0.id == flat.id } ?? flat
    }

    @State private var roomToDelete: Room?
    @State private var roomToEdit: Room?
    @State private var editedRoomName = ""
    @State private var showEditAlert = false
    @State private var showDeleteDialog = false

    @State private var roomName = ""
    @State private var rate = ""

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    unitRateCard
                    addRoomCard
                    roomsSection
                    actionButtons
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(currentFlat.name)
        .onAppear {
            rate = currentFlat.perUnitRate == 0
                ? ""
                : String(currentFlat.perUnitRate)
        }
        .alert("Edit Room Name", isPresented: $showEditAlert) {
            TextField("Room Name", text: $editedRoomName)
            Button("Cancel", role: .cancel) { }
            Button("Save") { editRoom() }
        }
        .confirmationDialog(
            "Delete this room?",
            isPresented: $showDeleteDialog
        ) {
            Button("Delete", role: .destructive) {
                deleteRoom()
            }
            Button("Cancel", role: .cancel) { }
        }
    }

    // MARK: - Unit Rate Card (UI SAME)

    private var unitRateCard: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "bolt.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)
                Text("Unit Rate")
                    .font(.title3.weight(.semibold))
                Spacer()
            }

            HStack {
                Image(systemName: "indianrupeesign")
                    .foregroundStyle(.secondary)
                    .frame(width: 24)

                TextField("Per unit rate", text: $rate)
                    .textFieldStyle(.plain)
                    .keyboardType(.decimalPad)
                    // 🔴 FIX: persist rate immediately
                    .onChange(of: rate) { newValue in
                        var updated = currentFlat
                        updated.perUnitRate = Double(newValue) ?? 0
                        appState.updateFlat(updated)
                    }
            }
            .padding(12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
        .padding(20)
        .background(.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
        .padding(.horizontal)
    }

    // MARK: - Add Room Card (UNCHANGED)

    private var addRoomCard: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "door.left.hand.open")
                    .font(.title2)
                    .foregroundStyle(.green)
                Text("Add a Room")
                    .font(.title3.weight(.semibold))
                Spacer()
            }

            HStack(spacing: 12) {
                HStack {
                    Image(systemName: "pencil.line")
                        .foregroundStyle(.secondary)
                    TextField("Room name", text: $roomName)
                        .textFieldStyle(.plain)
                        .submitLabel(.done)
                        .onSubmit(addRoom)
                }
                .padding(12)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                Button(action: addRoom) {
                    Image(systemName: "plus")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(
                            roomName.isEmpty
                                ? Color.green.opacity(0.4)
                                : Color.green,
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                }
                .disabled(roomName.isEmpty)
            }
        }
        .padding(20)
        .background(.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
        .padding(.horizontal)
    }

    // MARK: - Rooms Section (UI SAME)

    @ViewBuilder
    private var roomsSection: some View {
        if currentFlat.rooms.isEmpty {
            emptyRoomsState
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text("Rooms")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)

                VStack(spacing: 10) {
                    ForEach(currentFlat.rooms) { room in
                        roomRow(room)
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var emptyRoomsState: some View {
        VStack(spacing: 12) {
            Image(systemName: "square.split.2x2.slash")
                .font(.system(size: 44))
                .foregroundStyle(.tertiary)
            Text("No rooms yet")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("Add rooms to this flat to assign roommates.")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private func roomRow(_ room: Room) -> some View {
        let count = room.roommates.count
        let label = count == 1 ? "roommate" : "roommates"

        return NavigationLink {
            RoomDetailView(flat: currentFlat, room: room)
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue.opacity(0.12))
                        .frame(width: 48, height: 48)
                    Image(systemName: "bed.double.fill")
                        .foregroundStyle(.blue)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(room.name)
                        .font(.body.weight(.semibold))

                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.caption2)
                        Text("\(count) \(label)")
                            .font(.caption)
                    }
                    .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .background(.white, in: RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Action Buttons (UNCHANGED)

    private var actionButtons: some View {
        NavigationLink {
            MeterReadingView(flat: currentFlat)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "gauge.medium")
                Text("Proceed to Meter Reading")
                    .font(.body.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(.blue)
            .background(
                Color.blue.opacity(0.1),
                in: RoundedRectangle(cornerRadius: 16)
            )
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    // MARK: - Logic

    private func addRoom() {
        appState.addRoom(to: currentFlat, name: roomName)
        roomName = ""
    }

    private func deleteRoom() {
        var updated = currentFlat
        updated.rooms.removeAll { $0.id == roomToDelete?.id }
        appState.updateFlat(updated)
        roomToDelete = nil
    }

    private func editRoom() {
        var updated = currentFlat
        if let index = updated.rooms.firstIndex(where: { $0.id == roomToEdit?.id }) {
            updated.rooms[index].name = editedRoomName
        }
        appState.updateFlat(updated)
        roomToEdit = nil
    }
}
