import SwiftUI
import SwiftData
import UserNotifications

@main
struct SaunathonApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(AppModel.shared)
                .environment(AppModel.shared.router)
                .preferredColorScheme(.dark)
                .tint(.orange)
                .onOpenURL { AppModel.shared.router.handle(url: $0) }
        }
        .modelContainer(AppModel.shared.container)
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        MainActor.assumeIsolated {
            AppModel.shared.launch()
        }
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        guard let raw = response.notification.request.content.userInfo[NotificationService.sessionIDKey] as? String,
              let id = UUID(uuidString: raw) else { return }
        await MainActor.run {
            AppModel.shared.router.openAddTemperature(id)
        }
    }
}
