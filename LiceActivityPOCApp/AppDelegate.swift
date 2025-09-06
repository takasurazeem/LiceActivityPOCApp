//
//  AppDelegate.swift
//  LiceActivityPOCApp
//
//  Created by Takasur Azeem on 9/5/25.
//

import SwiftUI
import UserNotifications
import ActivityKit

class AppDelegate: NSObject, UIApplicationDelegate, ObservableObject {
    @MainActor private var liveActivityManager: LiveActivityManager?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Initialize Live Activity manager early in app lifecycle
        Task { @MainActor in
            liveActivityManager = LiveActivityManager()
        }
        
        // Request permission for notifications
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else {
                print("Notification permission denied")
            }
        }
        
        // Register for remote notifications
        UIApplication.shared.registerForRemoteNotifications()
        
        return true
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let token = tokenParts.joined()
        print("Device Token: \(token)")
        // Here you would typically send this token to your server
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register for remote notifications: \(error.localizedDescription)")
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        print("Received remote notification: \(userInfo)")
        completionHandler(.newData)
    }
    
    // MARK: - Live Activity Manager Access
    @MainActor
    var getLiveActivityManager: LiveActivityManager? {
        return liveActivityManager
    }
}
