import Foundation
import SwiftUI

public enum AccessibilityUtils {
    public static func announce(_ message: String) {
        DispatchQueue.main.async {
#if canImport(UIKit)
            UIAccessibility.post(notification: .announcement, argument: message)
#else
            // macOS or other platforms: fallback to print for testing
            print("A11Y ANNOUNCE: \(message)")
#endif
        }
    }

    public static func formattedTime(_ seconds: Double) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = seconds >= 3600 ? [.hour, .minute, .second] : [.minute, .second]
        formatter.unitsStyle = .positional
        formatter.zeroFormattingBehavior = .pad
        return formatter.string(from: seconds) ?? "0:00"
    }
}
