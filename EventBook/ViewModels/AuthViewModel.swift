import Foundation
import Combine
import FirebaseAuth

@MainActor
final class AuthViewModel: ObservableObject {
    @Published private(set) var account: Account?
    @Published private(set) var isCheckingSession = true
    @Published private(set) var isBusy = false
    @Published var errorMessage: String?
    @Published var notice: String?
    private let service = AuthService()
    private var listener: AuthStateDidChangeListenerHandle?

    init() {
        listener = service.listen { [weak self] account in
            Task { @MainActor in
                self?.account = account
                self?.isCheckingSession = false
            }
        }
    }

    deinit { if let listener { service.removeListener(listener) } }

    func authenticate(email: String, password: String, signUp: Bool) async {
        guard !isBusy else { return }
        isBusy = true
        errorMessage = nil
        defer { isBusy = false }
        do {
            if signUp { try await service.signUp(email: email, password: password) }
            else { try await service.signIn(email: email, password: password) }
        } catch { errorMessage = error.localizedDescription }
    }

    func signOut() {
        do {
            try service.signOut()
            errorMessage = nil
            notice = nil
        }
        catch { errorMessage = error.localizedDescription }
    }

    func resetPassword(email: String) async {
        guard !isBusy else { return }
        isBusy = true
        errorMessage = nil
        defer { isBusy = false }
        do {
            try await service.resetPassword(email: email)
            notice = "If an account exists for this email, check your inbox for reset instructions."
        } catch { errorMessage = error.localizedDescription }
    }
}
