import SwiftUI

@MainActor
struct ProfileView: View {
    let account: Account
    @ObservedObject var auth: AuthViewModel
    @State private var confirmLogout = false

    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    Image(systemName: "person.crop.circle.fill").font(.system(size: 64)).foregroundStyle(.indigo)
                    Text(account.email).font(.headline).textSelection(.enabled)
                    Text("Personal account").font(.subheadline).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity).padding(.vertical, 18)
            }
            Section("Account") {
                if let createdAt = account.createdAt { LabeledContent("Member since", value: createdAt.formatted(date: .abbreviated, time: .omitted)) }
                Button { Task { await auth.resetPassword(email: account.email) } } label: { Label("Reset password", systemImage: "key") }.disabled(auth.isBusy || account.email.isEmpty)
                if auth.isBusy { ProgressView() }
                if let notice = auth.notice { Text(notice).font(.footnote).foregroundStyle(.secondary) }
                if let error = auth.errorMessage { Text(error).font(.footnote).foregroundStyle(.red) }
            }
            Section("About") { LabeledContent("Application", value: "EventBook"); LabeledContent("Version", value: "1.0") }
            Section { Button(role: .destructive) { confirmLogout = true } label: { Label("Log out", systemImage: "rectangle.portrait.and.arrow.right") } }
        }
        .navigationTitle("Profile")
        .alert("Log out?", isPresented: $confirmLogout) {
            Button("Log out", role: .destructive) { auth.signOut() }
            Button("Cancel", role: .cancel) {}
        } message: { Text("Your events will stay in your account.") }
    }
}
