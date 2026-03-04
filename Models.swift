import Foundation

struct Flat: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var rooms: [Room]
    var perUnitRate: Double
    var totalBill: Double?
    var history: [BillSnapshot]

    init(
        id: UUID = UUID(),
        name: String,
        rooms: [Room] = [],
        perUnitRate: Double = 0,
        totalBill: Double? = nil,
        history: [BillSnapshot] = []
    ) {
        self.id = id
        self.name = name
        self.rooms = rooms
        self.perUnitRate = perUnitRate
        self.totalBill = totalBill
        self.history = history
    }
}

struct Room: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var roommates: [Person]
    var oldReading: Double?
    var currentReading: Double?

    init(
        id: UUID = UUID(),
        name: String,
        roommates: [Person] = [],
        oldReading: Double? = nil,
        currentReading: Double? = nil
    ) {
        self.id = id
        self.name = name
        self.roommates = roommates
        self.oldReading = oldReading
        self.currentReading = currentReading
    }
}

struct Person: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String

    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}

struct BillSnapshot: Identifiable, Hashable, Codable {
    let id: UUID
    let date: Date
    let totalBill: Double
    let split: [PersonBill]

    init(
        id: UUID = UUID(),
        date: Date,
        totalBill: Double,
        split: [PersonBill]
    ) {
        self.id = id
        self.date = date
        self.totalBill = totalBill
        self.split = split
    }
}

struct PersonBill: Identifiable, Hashable, Codable {
    let id: UUID
    let person: Person
    let commonSplit: Double
    let baseShare: Double
    let roomShare: Double

    init(
        id: UUID = UUID(),
        person: Person,
        commonSplit: Double,
        baseShare: Double,
        roomShare: Double
    ) {
        self.id = id
        self.person = person
        self.commonSplit = commonSplit
        self.baseShare = baseShare
        self.roomShare = roomShare
    }
}
