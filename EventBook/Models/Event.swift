import Foundation
import FirebaseFirestore

struct Event: Identifiable, Codable {
    @DocumentID var id: String? = nil
    var title: String
    var date: Date
    var location: String
    var notes: String
    var category: EventCategory
    var createdAt: Date = .now

    init(id: String? = nil, title: String, date: Date, location: String, notes: String, category: EventCategory, createdAt: Date = .now) {
        self.id = id
        self.title = title
        self.date = date
        self.location = location
        self.notes = notes
        self.category = category
        self.createdAt = createdAt
    }
}

enum EventCategory: String, Codable, CaseIterable, Identifiable {
    case meeting = "Meeting", birthday = "Birthday", academic = "Academic"
    case social = "Social", personal = "Personal", other = "Other"

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .meeting: return "person.2.fill"
        case .birthday: return "birthday.cake"
        case .academic: return "graduationcap.fill"
        case .social: return "party.popper.fill"
        case .personal: return "heart.fill"
        case .other: return "calendar"
        }
    }
}

struct Account: Identifiable {
    let id: String
    let email: String
    let createdAt: Date?
}
