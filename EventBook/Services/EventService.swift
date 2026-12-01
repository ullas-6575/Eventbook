import FirebaseFirestore

struct EventService {
    private func collection(_ uid: String) -> CollectionReference {
        Firestore.firestore().collection("users").document(uid).collection("events")
    }

    func listen(uid: String, onChange: @escaping (Result<[Event], Error>) -> Void) -> ListenerRegistration {
        collection(uid).order(by: "date").addSnapshotListener { snapshot, error in
            if let error { onChange(.failure(error)); return }
            guard let snapshot else { return }
            do {
                onChange(.success(try snapshot.documents.map { try $0.data(as: Event.self) }))
            } catch { onChange(.failure(error)) }
        }
    }

    func save(_ event: Event, uid: String) async throws {
        var data = try Firestore.Encoder().encode(event)
        if let id = event.id {
            data.removeValue(forKey: "createdAt")
            try await collection(uid).document(id).updateData(data)
        } else {
            try await collection(uid).document().setData(data)
        }
    }

    func delete(id: String, uid: String) async throws {
        try await collection(uid).document(id).delete()
    }
}
