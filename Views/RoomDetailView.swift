import SwiftUI

struct RoomDetailView: View {
    @EnvironmentObject var appState: AppState
    let flat: Flat
    let room: Room

    @State private var name = ""

    // MARK: - Edit / Delete Roommate State
    @State private var roommateToDelete: Person?
    @State private var roommateToEdit: Person?
    @State private var editedRoommateName = ""
    @State private var showEditAlert = false
    @State private var showDeleteDialog = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {

                    // MARK: - Room Info Header
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.blue.opacity(0.12))
                                .frame(width: 52, height: 52)
                            Image(systemName: "bed.double.fill")
                                .font(.title3)
                                .foregroundStyle(.blue)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(room.name)
                                .font(.title3.weight(.semibold))

                            let count = room.roommates.count
                            let label = count == 1 ? "roommate" : "roommates"
                            Text("\(count) \(label)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
                    .padding(20)
                    .background(.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
                    .padding(.horizontal)

                    // MARK: - Add Roommate
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: "person.badge.plus")
                                .font(.title2)
                                .foregroundStyle(.green)
                            Text("Add Roommate")
                                .font(.title3.weight(.semibold))
                            Spacer()
                        }

                        HStack(spacing: 12) {
                            HStack {
                                Image(systemName: "pencil.line")
                                    .foregroundStyle(.secondary)
                                TextField("Roommate name", text: $name)
                                    .textFieldStyle(.plain)
                                    .submitLabel(.done)
                                    .onSubmit(addRoommate)
                            }
                            .padding(12)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                            Button(action: addRoommate) {
                                Image(systemName: "plus")
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 44, height: 44)
                                    .background(
                                        name.isEmpty ? Color.green.opacity(0.4) : Color.green,
                                        in: RoundedRectangle(cornerRadius: 12)
                                    )
                            }
                            .disabled(name.isEmpty)
                            .animation(.easeInOut(duration: 0.2), value: name.isEmpty)
                        }
                    }
                    .padding(20)
                    .background(.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
                    .padding(.horizontal)

                    // MARK: - Roommates List
                    if room.roommates.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "person.slash")
                                .font(.system(size: 44))
                                .foregroundStyle(.tertiary)
                            Text("No roommates yet")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            Text("Add people living in this room above.")
                                .font(.subheadline)
                                .foregroundStyle(.tertiary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Roommates")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 4)

                            VStack(spacing: 10) {
                                ForEach(Array(room.roommates.enumerated()), id: \.element.id) { index, person in
                                    HStack(spacing: 14) {
                                        ZStack {
                                            Circle()
                                                .fill(personColor(index).opacity(0.15))
                                                .frame(width: 42, height: 42)
                                            Text(String(person.name.prefix(1)).uppercased())
                                                .font(.subheadline.weight(.bold))
                                                .foregroundStyle(personColor(index))
                                        }

                                        Text(person.name)
                                            .font(.body.weight(.medium))

                                        Spacer()
                                    }
                                    .padding(14)
                                    .background(
                                        .white,
                                        in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    )
                                    .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
                                    .contextMenu {
                                        Button {
                                            roommateToEdit = person
                                            editedRoommateName = person.name
                                            showEditAlert = true
                                        } label: {
                                            Label("Edit Name", systemImage: "pencil")
                                        }

                                        Button(role: .destructive) {
                                            roommateToDelete = person
                                            showDeleteDialog = true
                                        } label: {
                                            Label("Delete Roommate", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(room.name)
        .alert("Edit Roommate Name", isPresented: $showEditAlert) {
            TextField("Roommate Name", text: $editedRoommateName)
            Button("Cancel", role: .cancel) { }
            Button("Save") {
                editRoommate()
            }
        }
        .confirmationDialog(
            "Delete this roommate?",
            isPresented: $showDeleteDialog
        ) {
            Button("Delete", role: .destructive) {
                deleteRoommate()
            }
            Button("Cancel", role: .cancel) { }
        }
    }

    // MARK: - Actions

    private func addRoommate() {
        guard !name.isEmpty else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            appState.addRoommate(to: room, flat: flat, name: name)
        }
        name = ""
    }

    private func deleteRoommate() {
        guard let roommateToDelete else { return }

        var updatedFlat = flat

        for roomIndex in 0..<updatedFlat.rooms.count {
            if updatedFlat.rooms[roomIndex].id == room.id {
                updatedFlat.rooms[roomIndex].roommates.removeAll {
                    $0.id == roommateToDelete.id
                }
            }
        }

        appState.updateFlat(updatedFlat)
        self.roommateToDelete = nil
    }

    private func editRoommate() {
        guard let roommateToEdit else { return }

        var updatedFlat = flat

        for roomIndex in 0..<updatedFlat.rooms.count {
            if updatedFlat.rooms[roomIndex].id == room.id {
                for index in 0..<updatedFlat.rooms[roomIndex].roommates.count {
                    if updatedFlat.rooms[roomIndex].roommates[index].id == roommateToEdit.id {
                        updatedFlat.rooms[roomIndex].roommates[index].name = editedRoommateName
                    }
                }
            }
        }

        appState.updateFlat(updatedFlat)
        self.roommateToEdit = nil
    }

    // MARK: - Helpers

    private func personColor(_ index: Int) -> Color {
        let colors: [Color] = [.blue, .purple, .orange, .teal, .pink, .green, .indigo, .red]
        return colors[index % colors.count]
    }
}
