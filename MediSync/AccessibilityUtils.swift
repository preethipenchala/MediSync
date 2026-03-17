import SwiftUI

/// Accessibility helpers to standardize labels/hints and perform basic audits.
struct AccessibilityUtils {
    static func describeAppointment(_ appointment: DomainAppointment) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        return "Appointment with \(appointment.doctorName) on \(dateFormatter.string(from: appointment.scheduledAt))." 
    }
}

extension View {
    func accessibleAppointment(_ appointment: DomainAppointment) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel(AccessibilityUtils.describeAppointment(appointment))
    }
}
