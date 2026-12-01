import SwiftUI

@MainActor
struct DashboardView: View {
    @ObservedObject var model: EventViewModel
    let account: Account
    @State private var showForm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(model.now.formatted(date: .complete, time: .omitted)).font(.subheadline).foregroundStyle(.secondary)
                    Text("Hello, \(account.email.components(separatedBy: "@").first ?? "there")!")
                        .font(.title.bold())
                    Text("Here’s what’s on your calendar.").foregroundStyle(.secondary)
                }
                HStack(spacing: 10) {
                    metric("Upcoming", model.upcoming.count, "calendar.badge.clock")
                    metric("Past", model.past.count, "clock.arrow.circlepath")
                    metric("This week", model.thisWeek.count, "calendar")
                }
                EventLoadState(model: model)
                if !model.isLoading && model.errorMessage == nil {
                    Text("Next event").font(.title2.bold())
                    if let next = model.upcoming.first {
                        NavigationLink {
                            EventDetailView(model: model, eventID: next.id ?? "")
                        } label: {
                            VStack(alignment: .leading, spacing: 12) {
                                Label(next.category.rawValue, systemImage: next.category.icon).font(.subheadline)
                                Text(next.title).font(.title.bold())
                                Text(next.date.formatted(date: .abbreviated, time: .shortened))
                                if !next.location.isEmpty { Label(next.location, systemImage: "mappin.and.ellipse") }
                            }.frame(maxWidth: .infinity, alignment: .leading)
                                .padding(20).foregroundStyle(.white)
                                .background(Color.indigo.gradient, in: RoundedRectangle(cornerRadius: 22))
                        }.buttonStyle(.plain)
                    } else {
                        EmptyStateView(title: "No upcoming events", icon: "calendar.badge.plus", message: "Create an event to get started.")
                        Button { showForm = true } label: { Label("Create event", systemImage: "plus") }.buttonStyle(.borderedProminent)
                    }
                    if model.upcoming.count > 1 {
                        Text("Coming up").font(.title2.bold())
                        VStack(spacing: 0) {
                            ForEach(Array(model.upcoming.dropFirst().prefix(4))) { event in
                                NavigationLink {
                                    EventDetailView(model: model, eventID: event.id ?? "")
                                } label: {
                                    HStack { EventRowView(event: event); Spacer(); Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary) }
                                }.buttonStyle(.plain)
                                Divider()
                            }
                        }.padding(14).background(.background, in: RoundedRectangle(cornerRadius: 16))
                    }
                }
            }.padding(20)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("EventBook")
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button { showForm = true } label: { Label("Add event", systemImage: "plus") } } }
        .sheet(isPresented: $showForm) { EventFormView(model: model) }
    }

    private func metric(_ title: String, _ count: Int, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Image(systemName: icon).foregroundStyle(.indigo)
            Text(count.formatted()).font(.title2.bold())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(12)
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
    }
}
