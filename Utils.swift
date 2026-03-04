import Foundation

extension Double {
    func rounded2() -> Double {
        (self * 100).rounded() / 100
    }
}

extension Date {
    func formattedShort() -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: self)
    }
}
