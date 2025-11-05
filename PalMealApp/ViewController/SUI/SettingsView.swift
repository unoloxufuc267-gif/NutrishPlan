// MARK:- SettingsView.swift

import SwiftUI
import StoreKit
import MessageUI
import RealmSwift

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var isShowingMailView = false
    @Published var isShowingDeleteAlert = false
    
    var mailResult: Result<MFMailComposeResult, Error>? = nil
    
    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    
    func requestReview() {
        if let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
            SKStoreReviewController.requestReview(in: scene)
        }
    }
    
    func shareApp() {
        guard let url = URL(string: "https://apps.apple.com/app/id6754943806") else { return } // Replace with your App Store URL
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.windows.first?.rootViewController?.present(activityVC, animated: true, completion: nil)
        }
    }
    
    func openAppSettings() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(settingsUrl) else {
            return
        }
        UIApplication.shared.open(settingsUrl)
    }
    
    func openURL(with string: String) {
        guard let url = URL(string: string), UIApplication.shared.canOpenURL(url) else { return }
        UIApplication.shared.open(url)
    }
    
    func deleteAllData() {
        // Here you would clear UserDefaults, Realm, etc.
        // For Realm, the easiest way is to delete the file.
        if let realmURL = Realm.Configuration.defaultConfiguration.fileURL {
            do {
                try FileManager.default.removeItem(at: realmURL)
                // Also clear UserDefaults
                if let bundleID = Bundle.main.bundleIdentifier {
                    UserDefaults.standard.removePersistentDomain(forName: bundleID)
                }
                
                // Exit the app to reflect changes
                exit(0)
                
            } catch {
                print("Error deleting Realm file: \(error)")
            }
        }
    }
}


struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("General")) {
                    Button(action: viewModel.requestReview) {
                        SettingsRowView(iconName: "star.fill", title: "Rate App", tintColor: .yellow)
                    }
                    
                    Button(action: viewModel.shareApp) {
                        SettingsRowView(iconName: "square.and.arrow.up.fill", title: "Share App", tintColor: .blue)
                    }
                }
                
                Section(header: Text("Support")) {
                    Button(action: {
                        if MFMailComposeViewController.canSendMail() {
                            viewModel.isShowingMailView = true
                        } else {
                            print("Mail services are not available")
                            // You could show an alert here
                        }
                    }) {
                        SettingsRowView(iconName: "envelope.fill", title: "Contact Developer", tintColor: .gray)
                    }
                    .disabled(!MFMailComposeViewController.canSendMail())
                    
                    Button(action: {
                        viewModel.openURL(with: "https://sites.google.com/view/nourish-plan/privacy-policy") // Replace with your URL
                    }) {
                        SettingsRowView(iconName: "lock.shield.fill", title: "Privacy Policy", tintColor: .green)
                    }
                }
                
                Section(header: Text("Notifications")) {
                    Button(action: viewModel.openAppSettings) {
                        SettingsRowView(iconName: "bell.badge.fill", title: "Notification Settings", tintColor: .orange)
                    }
                }
                
                Section(header: Text("Danger Zone")) {
                    Button(action: {
                        viewModel.isShowingDeleteAlert = true
                    }) {
                        SettingsRowView(iconName: "trash.fill", title: "Delete All Data", tintColor: .red)
                    }
                }
                
                Section(footer: Text("App Version \(viewModel.appVersion)")) {
                    EmptyView()
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $viewModel.isShowingMailView) {
                MailView(isShowing: $viewModel.isShowingMailView, result: $viewModel.mailResult)
            }
            .alert("Are you sure?", isPresented: $viewModel.isShowingDeleteAlert) {
                Button("Delete", role: .destructive, action: viewModel.deleteAllData)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This action is irreversible and will delete all your pets, logs, and settings.")
            }
        }
        .tint(.primaryText)
    }
}

// MailView requires a UIKit wrapper
struct MailView: UIViewControllerRepresentable {
    @Binding var isShowing: Bool
    @Binding var result: Result<MFMailComposeResult, Error>?

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        @Binding var isShowing: Bool
        @Binding var result: Result<MFMailComposeResult, Error>?

        init(isShowing: Binding<Bool>, result: Binding<Result<MFMailComposeResult, Error>?>) {
            _isShowing = isShowing
            _result = result
        }

        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            defer {
                isShowing = false
            }
            if let error = error {
                self.result = .failure(error)
            } else {
                self.result = .success(result)
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        return Coordinator(isShowing: $isShowing, result: $result)
    }

    func makeUIViewController(context: UIViewControllerRepresentableContext<MailView>) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.mailComposeDelegate = context.coordinator
        vc.setToRecipients(["support@nourishplan.app"]) // Replace with your email
        vc.setSubject("Feedback for Nutrish Plan App")
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: UIViewControllerRepresentableContext<MailView>) {}
}
