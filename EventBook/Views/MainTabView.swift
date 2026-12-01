import SwiftUI
import Combine

@MainActor
struct MainTabView: View {
    let account: Account
    @ObservedObject var auth: AuthViewModel
    @StateObject private var model: EventViewModel
    @Environment(\.scenePhase) private var scenePhase
    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    init(account: Account, auth: AuthViewModel) {
        self.account = account
        self.auth = auth
        _model = StateObject(wrappedValue: EventViewModel(uid: account.id))
    }

    var body: some View {
        TabView {
            NavigationStack { DashboardView(model: model, account: account) }
                .tabItem { Label("Home", systemImage: "house.fill") }
            NavigationStack { AllEventsView(model: model) }
                .tabItem { Label("Events", systemImage: "calendar") }
            NavigationStack { ProfileView(account: account, auth: auth) }
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        }
        .onAppear { model.start() }
        .onDisappear { model.stop() }
        .onReceive(timer) { _ in model.refreshClock() }
        .onChange(of: scenePhase) { phase in if phase == .active { model.refreshClock() } }
    }
}

@MainActor
struct EventRowView: View {
    let event: Event
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: event.category.icon)
                .font(.title3).foregroundStyle(.indigo)
                .frame(width: 44, height: 44)
                .background(Color.indigo.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 5) {
                Text(event.title).font(.headline)
                Text(event.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.subheadline).foregroundStyle(.secondary)
                if !event.location.isEmpty {
                    Label(event.location, systemImage: "mappin").font(.caption).foregroundStyle(.secondary)
                }
            }
        }.padding(.vertical, 4)
    }
}

@MainActor
struct EventLoadState: View {
    @ObservedObject var model: EventViewModel
    var body: some View {
        if model.isLoading {
            ProgressView("Loading events…").frame(maxWidth: .infinity)
        } else if let error = model.errorMessage {
            VStack(alignment: .leading, spacing: 8) {
                Label("Could not load events", systemImage: "exclamationmark.triangle").font(.headline)
                Text(error).font(.footnote).foregroundStyle(.secondary)
                Button("Retry") { model.retry() }
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct EmptyStateView: View {
    let title: String
    let icon: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 38)).foregroundStyle(.secondary)
            Text(title).font(.headline)
            Text(message).font(.subheadline).foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal, 12)
    }
}
