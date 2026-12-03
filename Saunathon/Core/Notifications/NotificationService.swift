import Foundation
import UserNotifications

enum NotificationService {
    static let sessionIDKey = "sessionID"

    static func requestAuthorization() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    static func notifyWorkoutFound(_ session: SaunaSession) {
        let content = UNMutableNotificationContent()
        content.title = "Sauna workout found"
        let time = session.startedAt.formatted(date: .omitted, time: .shortened)
        let minutes = Int((session.duration / 60).rounded())
        content.body = "\(time) · \(minutes) min · add the temperature"
        content.sound = .default
        content.userInfo = [sessionIDKey: session.id.uuidString]
        let request = UNNotificationRequest(identifier: session.id.uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    static func clear(_ sessionID: UUID) {
        let id = [sessionID.uuidString]
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: id)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: id)
    }
}
