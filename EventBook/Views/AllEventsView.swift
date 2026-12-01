import SwiftUI

@MainActor
struct AllEventsView: View {
    @ObservedObject var model: EventViewModel
    @State private var search = ""
    @State private var showPast = false
    @State private var category: EventCategory?
    @State private var showForm = false
    @State private var pendingDelete: Event?
    @State private var confirmingDelete = false
    @State private var deleteError: String?
    @State private var deleting = false

    private var filtered: [Event] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return (showPast ? model.past : model.upcoming).filter { event in
            (category == nil || event.category == category) &&
            (term.isEmpty || [event.title, event.location, event.category.rawValue].contains { $0.localizedCaseInsensitiveContains(term) })
        }
    }

    var body: some View {
        List {
            Section {
                Picker("Time", selection: $showPast) {
                    Text("Upcoming").tag(false)
                    Text("Past").tag(true)
                }.pickerStyle(.segmented)
                Picker("Category", selection: $category) {
                    Text("All categories").tag(nil as EventCategory?)
                    ForEach(EventCategory.allCases) { Text($0.rawValue).tag(Optional($0)) }
                }
            }
            if model.isLoading || model.errorMessage != nil {
                EventLoadState(model: model)
            } else if filtered.isEmpty {
                EmptyStateView(title: "No events found", icon: "calendar", message: "Try a different search or add an event.")
            } else {
                Section(showPast ? "Past events" : "Upcoming events") {
                    ForEach(filtered) { event in
                        NavigationLink { EventDetailView(model: model, eventID: event.id ?? "") } label: { EventRowView(event: event) }
                            .swipeActions(allowsFullSwipe: false) {
                                Button(role: .destructive) { pendingDelete = event; confirmingDelete = true } label: { Label("Delete", systemImage: "trash") }
                                    .disabled(deleting)
                            }
                    }
                }
            }
        }
        .navigationTitle("All Events")
        .searchable(text: $search, prompt: "Title, location or category")
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button { showForm = true } label: { Label("Add event", systemImage: "plus") } } }
        .sheet(isPresented: $showForm) { EventFormView(model: model) }
        .alert("Delete event?", isPresented: $confirmingDelete, presenting: pendingDelete) { event in
            Button("Delete", role: .destructive) {
                deleting = true
                Task {
                    defer { deleting = false; pendingDelete = nil }
                    do { try await model.delete(event) } catch { deleteError = error.localizedDescription }
                }
            }
            Button("Cancel", role: .cancel) { pendingDelete = nil }
        } message: { event in Text("\(event.title) will be permanently deleted.") }
        .alert("Could not delete event", isPresented: Binding(get: { deleteError != nil }, set: { if !$0 { deleteError = nil } })) {
            Button("OK") { deleteError = nil }
        } message: { Text(deleteError ?? "") }
    }
}
