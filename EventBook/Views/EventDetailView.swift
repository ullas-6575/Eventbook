import SwiftUI

@MainActor
struct EventDetailView: View {
    @ObservedObject var model: EventViewModel
    let eventID: String
    @Environment(\.dismiss) private var dismiss
    @State private var showEdit = false
    @State private var confirmDelete = false
    @State private var deleting = false
    @State private var error: String?
    private var event: Event? { model.events.first { $0.id == eventID } }

    var body: some View {
        Group {
            if let event {
                List {
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Label(event.category.rawValue, systemImage: event.category.icon).font(.subheadline.weight(.semibold)).foregroundStyle(.indigo)
                            Text(event.title).font(.largeTitle.bold())
                            Text(event.date >= model.now ? "Upcoming" : "Past").font(.caption.bold())
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(Color.indigo.opacity(0.12), in: Capsule())
                        }.padding(.vertical, 10)
                    }
                    Section("When & where") {
                        Label(event.date.formatted(date: .complete, time: .omitted), systemImage: "calendar")
                        Label(event.date.formatted(date: .omitted, time: .shortened), systemImage: "clock")
                        Label(event.location.isEmpty ? "No location specified" : event.location, systemImage: "mappin.and.ellipse")
                    }
                    Section("Description") { Text(event.notes.isEmpty ? "No description added." : event.notes) }
                    Section {
                        Button(role: .destructive) { confirmDelete = true } label: { Label("Delete event", systemImage: "trash") }.disabled(deleting)
                        if deleting { ProgressView("Deleting…") }
                        if let error { Text(error).foregroundStyle(.red) }
                    }
                }
                .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Edit") { showEdit = true }.disabled(deleting) } }
                .sheet(isPresented: $showEdit) { EventFormView(model: model, event: event) }
                .alert("Delete this event?", isPresented: $confirmDelete) {
                    Button("Delete", role: .destructive) {
                        deleting = true
                        Task {
                            defer { deleting = false }
                            do { try await model.delete(event); dismiss() } catch { self.error = error.localizedDescription }
                        }
                    }
                    Button("Cancel", role: .cancel) {}
                } message: { Text("This cannot be undone.") }
            } else {
                EmptyStateView(title: "Event unavailable", icon: "calendar.badge.exclamationmark", message: "This event may have been deleted.")
            }
        }.navigationTitle("Event Details").navigationBarTitleDisplayMode(.inline)
    }
}
