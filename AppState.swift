import SwiftUI

final class AppState: ObservableObject {

    @Published var flats: [Flat] = [] {
        didSet { save() }
    }

    @Published var selectedFlat: Flat?

    private let storageKey = "ElectricityTrackerFlats"

    // MARK: - Init
    init() {
        load()
    }

    // MARK: - Flat
    func createFlat(name: String) {
        flats.append(Flat(name: name))
    }

    func updateFlat(_ flat: Flat) {
        guard let index = flats.firstIndex(where: { $0.id == flat.id }) else { return }
        flats[index] = flat
    }

    // MARK: - Room
    func addRoom(to flat: Flat, name: String) {
        var updated = flat
        updated.rooms.append(Room(name: name))
        updateFlat(updated)
    }

    func addRoommate(to room: Room, flat: Flat, name: String) {
        var updated = flat
        guard let index = updated.rooms.firstIndex(where: { $0.id == room.id }) else { return }
        updated.rooms[index].roommates.append(Person(name: name))
        updateFlat(updated)
    }

    // MARK: - BILL LOGIC 
    func generateBill(
        for flat: Flat,
        commonSplit: Double
    ) -> [PersonBill] {

        let rooms = flat.rooms

        let allPeople = rooms.flatMap { $0.roommates }
        guard !allPeople.isEmpty else { return [] }

        guard flat.perUnitRate > 0 else { return [] }

        let commonPerPerson =
            commonSplit / Double(allPeople.count)

        var result: [PersonBill] = []

        for room in rooms {

            
            guard
                let old = room.oldReading,
                let current = room.currentReading,
                current > old,
                !room.roommates.isEmpty
            else {
                continue
            }

            let unitsUsed = current - old
            let roomBill = unitsUsed * flat.perUnitRate
            let perPersonRoomShare =
                roomBill / Double(room.roommates.count)

            for person in room.roommates {
                result.append(
                    PersonBill(
                        person: person,
                        commonSplit: commonPerPerson,
                        baseShare: 0,
                        roomShare: perPersonRoomShare
                    )
                )
            }
        }

        return result
    }

    // MARK: - Save Bill
    func saveBill(flat: Flat, split: [PersonBill]) {
        var updated = flat

        updated.history.append(
            BillSnapshot(
                date: Date(),
                totalBill: flat.totalBill ?? 0,
                split: split
            )
        )

        
        updated.rooms = updated.rooms.map {
            var room = $0
            room.oldReading = room.currentReading
            return room
        }

        updateFlat(updated)
    }

    // MARK: - Persistence
    private func save() {
        guard let data = try? JSONEncoder().encode(flats) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let saved = try? JSONDecoder().decode([Flat].self, from: data)
        else { return }

        flats = saved
    }
}

extension Double {
    func rounded2() -> String {
        String(format: "%.2f", self)
    }
}
