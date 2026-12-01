import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class EventViewModel: ObservableObject {
    @Published private(set) var events: [Event] = []
    @Published private(set) var isLoading = true
    @Published var errorMessage: String?
    @Published private(set) var now = Date.now
    private let uid: String
    private let service = EventService()
    private var listener: ListenerRegistration?
    private var generation = 0

    init(uid: String) { self.uid = uid }
    deinit { listener?.remove() }

    var upcoming: [Event] { events.filter { $0.date >= now } }
    var past: [Event] { events.filter { $0.date < now }.reversed() }
    var thisWeek: [Event] { events.filter { Calendar.current.isDate($0.date, equalTo: now, toGranularity: .weekOfYear) } }

    func refreshClock() { now = .now }

    func start() {
        guard listener == nil else { return }
        generation += 1
        let token = generation
        isLoading = true
        errorMessage = nil
        refreshClock()
        listener = service.listen(uid: uid) { [weak self] result in
            Task { @MainActor in
                guard let self, self.generation == token else { return }
                self.isLoading = false
                switch result {
                case .success(let events): self.events = events; self.errorMessage = nil
                case .failure(let error): self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    func stop() {
        generation += 1
        listener?.remove()
        listener = nil
        events = []
        errorMessage = nil
        isLoading = true
    }

    func retry() { stop(); start() }
    func save(_ event: Event) async throws { try await service.save(event, uid: uid) }
    func delete(_ event: Event) async throws {
        guard let id = event.id else { return }
        try await service.delete(id: id, uid: uid)
    }
}
