//
//  LiveActivityManager.swift
//  LiceActivityPOCApp
//
//  Created by Copilot on 9/5/25.
//
//  Responsibilities:
//  - Observe push-to-start token (iOS 17.2+) and log it
//  - Observe authorization state and log transitions
//  - Manage active activity references for updates/end
//
//  Notes:
//  - Managed by AppDelegate for app-wide lifecycle
//  - Primary retrieval path is Xcode console logs
//  - Focuses on push-to-start workflow
//

import Foundation
import ActivityKit
import OSLog

@MainActor
final class LiveActivityManager: ObservableObject {
    @Published private(set) var pushToStartTokenHex: String = ""
    @Published private(set) var areActivitiesEnabled: Bool = false
    
    private var tokenTask: Task<Void, Never>? = nil
    private var activityUpdatesTask: Task<Void, Never>? = nil
    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "LiveActivity", category: "LiveActivityManager")
    
    init() {
        setup()
    }
    
    private func setup() {
        if #available(iOS 17.2, *) {
            observeAuthorization()
            observePushToStartToken()
            observeActivityUpdates()
        } else {
            log.info("Push-to-start requires iOS 17.2+.")
        }
    }
    
    private func observeAuthorization() {
        let info = ActivityAuthorizationInfo()
        areActivitiesEnabled = info.areActivitiesEnabled
        log.info("Authorization initial areActivitiesEnabled=\(self.areActivitiesEnabled, privacy: .public)")
        
        // Log current activities count for debugging
        let currentActivities = Activity<live_activityAttributes>.activities
        log.info("Current active activities count: \(currentActivities.count, privacy: .public)")
        for activity in currentActivities {
            log.info("Existing activity: id=\(activity.id, privacy: .public) state=\(String(describing: activity.activityState), privacy: .public)")
        }
    }
    
    private func observePushToStartToken() {
        guard #available(iOS 17.2, *) else { return }
        tokenTask?.cancel()
        tokenTask = Task { [weak self] in
            guard let self else { return }
            self.log.info("Starting pushToStartTokenUpdates observation")
            
            // Log initial state
            let authInfo = ActivityAuthorizationInfo()
            self.log.info("ActivityAuthorizationInfo: areActivitiesEnabled=\(authInfo.areActivitiesEnabled, privacy: .public)")
            
            for await tokenData in Activity<live_activityAttributes>.pushToStartTokenUpdates {
                let hex = tokenData.map { String(format: "%02x", $0) }.joined()
                await MainActor.run {
                    self.pushToStartTokenHex = hex
                }
                self.log.notice("🚀 Push-To-Start Token (hex): \(hex, privacy: .public)")
                self.log.notice("🚀 Token length: \(tokenData.count, privacy: .public) bytes")
            }
            self.log.info("pushToStartTokenUpdates sequence ended")
        }
    }

    private func observeActivityUpdates() {
        activityUpdatesTask?.cancel()
        activityUpdatesTask = Task { [weak self] in
            guard let self else { return }
            self.log.info("🔍 Observing Activity<live_activityAttributes>.activityUpdates")
            self.log.info("🔍 Activity type: \(String(describing: live_activityAttributes.self), privacy: .public)")
            
            for await activity in Activity<live_activityAttributes>.activityUpdates {
                self.log.notice("📱 Activity update received: id=\(activity.id, privacy: .public) state=\(String(describing: activity.activityState), privacy: .public)")
                self.log.notice("📱 Activity attributes: \(activity.attributes.name, privacy: .public)")
                self.log.notice("📱 Activity content state: \(activity.content.state.emoji, privacy: .public)")
                
                if activity.activityState == .active {
                    self.log.notice("✅ Activity became ACTIVE: id=\(activity.id, privacy: .public)")
                    // Observe per-activity push token
                    Task { [weak activity, weak self] in
                        guard let activity, let self else { return }
                        for await tokenData in activity.pushTokenUpdates {
                            let hex = tokenData.map { String(format: "%02x", $0) }.joined()
                            self.log.notice("🔑 Per-activity push token id=\(activity.id, privacy: .public) token=\(hex, privacy: .public)")
                        }
                    }
                } else if activity.activityState == .ended {
                    self.log.notice("🛑 Activity ENDED: id=\(activity.id, privacy: .public)")
                } else if activity.activityState == .dismissed {
                    self.log.notice("👋 Activity DISMISSED: id=\(activity.id, privacy: .public)")
                }
            }
            self.log.info("activityUpdates sequence ended")
        }
    }
    
    // MARK: - Cleanup
    deinit {
        tokenTask?.cancel()
        activityUpdatesTask?.cancel()
    }
}
