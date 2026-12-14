//
//  NotificationService.swift
//  Matcha
//

import UserNotifications

final class NotificationService {
    /// Shows the iOS prompt the first time; afterwards returns the answer the user gave there.
    func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])) ?? false
    }
}
