import SwiftUI

@MainActor
struct LoginView: View {
    @ObservedObject var auth: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false
    private var cleanEmail: String { email.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var validEmail: Bool { cleanEmail.contains("@") && cleanEmail.contains(".") }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 48)).foregroundStyle(.indigo)
                    Text("EventBook").font(.largeTitle.bold())
                    Text("Make time for what matters.").foregroundStyle(.secondary)
                }
                .padding(.vertical, 30)
                Text(isSignUp ? "Create your account" : "Welcome back").font(.title2.bold())
                VStack(spacing: 12) {
                    TextField("Email address", text: $email)
                        .textContentType(.emailAddress).keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    Divider()
                    SecureField("Password", text: $password)
                        .textContentType(isSignUp ? .newPassword : .password)
                }
                .padding(16)
                .background(.background, in: RoundedRectangle(cornerRadius: 16))
                if isSignUp { Text("Use at least 6 characters.").font(.footnote).foregroundStyle(.secondary) }
                if let error = auth.errorMessage { Text(error).font(.footnote).foregroundStyle(.red) }
                if let notice = auth.notice { Text(notice).font(.footnote).foregroundStyle(.secondary) }
                Button {
                    Task { await auth.authenticate(email: cleanEmail, password: password, signUp: isSignUp) }
                } label: {
                    HStack {
                        if auth.isBusy { ProgressView().tint(.white) }
                        Text(isSignUp ? "Sign up" : "Log in").fontWeight(.semibold)
                    }.frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .disabled(!validEmail || (isSignUp ? password.count < 6 : password.isEmpty) || auth.isBusy)
                if !isSignUp {
                    Button("Forgot password?") { Task { await auth.resetPassword(email: cleanEmail) } }
                        .disabled(!validEmail || auth.isBusy)
                }
                Button(isSignUp ? "Already have an account? Log in" : "New here? Create an account") {
                    isSignUp.toggle(); auth.errorMessage = nil; auth.notice = nil
                }.disabled(auth.isBusy)
            }.padding(24).frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .scrollDismissesKeyboard(.interactively)
    }
}
