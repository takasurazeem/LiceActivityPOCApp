//
//  ContentView.swift
//  LiceActivityPOCApp
//
//  Created by Takasur Azeem on 9/5/25.
//

import SwiftUI
import ActivityKit

struct ContentView: View {
    @EnvironmentObject private var liveActivityManager: LiveActivityManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Live Activity POC")
                .font(.title2)
                .bold()
            if #available(iOS 17.2, *) {
                Group {
                    if liveActivityManager.pushToStartTokenHex.isEmpty {
                        Text("Waiting for push-to-start token...")
                            .foregroundStyle(.secondary)
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Push-To-Start Token (read-only)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            ScrollView {
                                Text(liveActivityManager.pushToStartTokenHex)
                                    .font(.footnote.monospaced())
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(maxHeight: 120)
                        }
                    }
                }
            } else {
                Text("Requires iOS 17.2+")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("Live Activities are started exclusively via push notifications from the server.")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("Push-to-start token is logged to console via Logger.")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
