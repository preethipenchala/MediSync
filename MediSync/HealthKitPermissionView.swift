import SwiftUI

struct HealthKitPermissionView: View {
    @StateObject private var hk = HealthKitManager.shared
    @State private var isRequesting = false
    
    var body: some View {
        VStack(spacing: 16) {
            if hk.isAuthorized {
                Label("Health access granted", systemImage: "heart.fill")
                    .foregroundColor(DSColors.success)
            } else {
                Label("Health access not granted", systemImage: "heart.slash")
                    .foregroundColor(DSColors.warning)
            }
            
            Button(action: {
                Task {
                    isRequesting = true
                    do {
                        try await hk.requestAuthorization()
                    } catch {
                        print("HealthKit auth failed: \(error)")
                    }
                    isRequesting = false
                }
            }) {
                Text(hk.isAuthorized ? "Re-check Authorization" : "Request Health Permissions")
            }
            .disabled(isRequesting)
        }
        .padding()
        .background(DSColors.surfaceElevated)
        .cornerRadius(12)
    }
}

#Preview {
    HealthKitPermissionView()
}
