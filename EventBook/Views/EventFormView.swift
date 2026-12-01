import SwiftUI

@MainActor
struct EventFormView: View {
    @ObservedObject var model: EventViewModel
    private let original: Event?
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var date: Date
    @State private var location: String
    @State private var notes: String
    @State private var category: EventCategory
    @State private var saving = false
    @State private var error: String?

    init(model: EventViewModel, event: Event? = nil) {
        self.model = model
        original = event
        _title = State(initialValue: event?.title ?? "")
        _date = State(initialValue: event?.date ?? Date().addingTimeInterval(3600))
        _location = State(initialValue: event?.location ?? "")
        _notes = State(initialValue: event?.notes ?? "")
        _category = State(initialValue: event?.category ?? .personal)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Event information") {
                    TextField("Event name (required)", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(EventCategory.allCases) { Label($0.rawValue, systemImage: $0.icon).tag($0) }
                    }
                    TextField("Location", text: $location)
                }
                Section("When") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute)
                }
                Section("Description") {
                    TextEditor(text: $notes).frame(minHeight: 110).accessibilityLabel("Event description")
                }
                if let error { Section { Text(error).foregroundStyle(.red) } }
                if saving { Section { ProgressView("Saving…") } }
            }
            .disabled(saving)
            .navigationTitle(original == nil ? "New Event" : "Edit Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() }.disabled(saving) }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { Task { await save() } }
                        .disabled(saving || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || title.count > 150 || location.count > 300 || notes.count > 4000)
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }.interactiveDismissDisabled(saving)
    }

    private func save() async {
        guard !saving else { return }
        saving = true
        error = nil
        defer { saving = false }
        let event = Event(id: original?.id, title: title.trimmingCharacters(in: .whitespacesAndNewlines), date: date, location: location.trimmingCharacters(in: .whitespacesAndNewlines), notes: notes, category: category, createdAt: original?.createdAt ?? .now)
        do { try await model.save(event); dismiss() }
        catch { self.error = error.localizedDescription }
    }
}
