//
//  TelemedicineView.swift
//  MediSync - Features/Telemedicine
//
//  Video consultation with doctors using WebRTC-style interface.
//

import SwiftUI
import Combine
import AVFoundation

// MARK: - Call State

enum CallState: Equatable {
    case idle
    case connecting
    case ringing
    case active(duration: TimeInterval)
    case ended(reason: String)
    
    var displayText: String {
        switch self {
        case .idle: return "Ready"
        case .connecting: return "Connecting..."
        case .ringing: return "Ringing..."
        case .active(let duration):
            let mins = Int(duration) / 60
            let secs = Int(duration) % 60
            return String(format: "%02d:%02d", mins, secs)
        case .ended(let reason): return reason
        }
    }
}

// MARK: - Telemedicine View

struct TelemedicineView: View {
    let appointment: Appointment
    @StateObject private var viewModel: TelemedicineViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(appointment: Appointment) {
        self.appointment = appointment
        _viewModel = StateObject(wrappedValue: TelemedicineViewModel(appointment: appointment))
    }
    
    var body: some View {
        ZStack {
            // Background - remote video placeholder
            Color.black
                .ignoresSafeArea()
            
            // Remote video area
            VStack {
                if case .active = viewModel.callState {
                    RemoteVideoView(doctorName: appointment.doctorName)
                } else {
                    CallingStateView(
                        doctorName: appointment.doctorName,
                        specialization: appointment.specialization,
                        callState: viewModel.callState
                    )
                }
            }
            
            // Local video preview (PiP)
            VStack {
                HStack {
                    Spacer()
                    LocalVideoPreview(isCameraOn: viewModel.isCameraOn)
                        .frame(width: 120, height: 170)
                        .cornerRadius(12)
                        .shadow(radius: 8)
                        .padding(.trailing, 16)
                        .padding(.top, 60)
                }
                Spacer()
            }
            
            // Controls overlay
            VStack {
                // Top bar
                HStack {
                    Button {
                        viewModel.endCall()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3)
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 2) {
                        Text(appointment.doctorName)
                            .font(DSFonts.bodyMedium)
                            .foregroundColor(.white)
                        Text(viewModel.callState.displayText)
                            .font(DSFonts.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    Button {
                        viewModel.toggleChat()
                    } label: {
                        Image(systemName: "message.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                Spacer()
                
                // Bottom controls
                CallControlsBar(viewModel: viewModel, onEndCall: {
                    viewModel.endCall()
                    dismiss()
                })
            }
            
            // Chat overlay
            if viewModel.showChat {
                ChatOverlayView(viewModel: viewModel)
                    .transition(.move(edge: .trailing))
            }
        }
        .statusBarHidden(true)
        .task {
            await viewModel.startCall()
        }
    }
}

// MARK: - Remote Video View

struct RemoteVideoView: View {
    let doctorName: String
    
    var body: some View {
        ZStack {
            // Placeholder for actual WebRTC video stream
            LinearGradient(
                colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 16) {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 120, height: 120)
                    .overlay(
                        Text(doctorName.prefix(1))
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white)
                    )
                
                Text(doctorName)
                    .font(DSFonts.headlineSmall)
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Calling State View

struct CallingStateView: View {
    let doctorName: String
    let specialization: String
    let callState: CallState
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Animated ring
            ZStack {
                ForEach(0..<3) { i in
                    Circle()
                        .stroke(Color.white.opacity(0.3 - Double(i) * 0.1), lineWidth: 2)
                        .frame(width: CGFloat(120 + i * 30), height: CGFloat(120 + i * 30))
                }
                
                Circle()
                    .fill(LinearGradient(
                        colors: [DSColors.primary, DSColors.secondary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Text(doctorName.prefix(1))
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.white)
                    )
            }
            
            Text(doctorName)
                .font(DSFonts.headlineMedium)
                .foregroundColor(.white)
            
            Text(specialization)
                .font(DSFonts.bodyMedium)
                .foregroundColor(.white.opacity(0.7))
            
            Text(callState.displayText)
                .font(DSFonts.bodyLarge)
                .foregroundColor(.white.opacity(0.9))
            
            Spacer()
        }
    }
}

// MARK: - Local Video Preview

struct LocalVideoPreview: View {
    let isCameraOn: Bool
    
    var body: some View {
        ZStack {
            if isCameraOn {
                // Placeholder for camera preview
                Color.gray.opacity(0.3)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white.opacity(0.5))
                    )
            } else {
                Color.black
                    .overlay(
                        VStack(spacing: 4) {
                            Image(systemName: "video.slash.fill")
                                .foregroundColor(.white.opacity(0.5))
                            Text("Camera Off")
                                .font(DSFonts.caption)
                                .foregroundColor(.white.opacity(0.5))
                        }
                    )
            }
        }
    }
}

// MARK: - Call Controls Bar

struct CallControlsBar: View {
    @ObservedObject var viewModel: TelemedicineViewModel
    let onEndCall: () -> Void
    
    var body: some View {
        HStack(spacing: 24) {
            CallControlButton(
                icon: viewModel.isMuted ? "mic.slash.fill" : "mic.fill",
                label: viewModel.isMuted ? "Unmute" : "Mute",
                isActive: !viewModel.isMuted
            ) {
                viewModel.toggleMute()
            }
            
            CallControlButton(
                icon: viewModel.isCameraOn ? "video.fill" : "video.slash.fill",
                label: viewModel.isCameraOn ? "Camera" : "Camera Off",
                isActive: viewModel.isCameraOn
            ) {
                viewModel.toggleCamera()
            }
            
            // End call button
            Button(action: onEndCall) {
                Image(systemName: "phone.down.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 64, height: 64)
                    .background(Color.red)
                    .clipShape(Circle())
            }
            .accessibilityLabel("End Call")
            
            CallControlButton(
                icon: viewModel.isSpeakerOn ? "speaker.wave.3.fill" : "speaker.fill",
                label: "Speaker",
                isActive: viewModel.isSpeakerOn
            ) {
                viewModel.toggleSpeaker()
            }
            
            CallControlButton(
                icon: "arrow.up.doc.fill",
                label: "Share",
                isActive: true
            ) {
                // File sharing
            }
        }
        .padding(.vertical, 24)
        .padding(.horizontal)
        .background(.ultraThinMaterial)
    }
}

struct CallControlButton: View {
    let icon: String
    let label: String
    let isActive: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(isActive ? .white : .white.opacity(0.5))
                    .frame(width: 48, height: 48)
                    .background(isActive ? .white.opacity(0.2) : .white.opacity(0.1))
                    .clipShape(Circle())
                
                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .accessibilityLabel(label)
    }
}

// MARK: - Chat Overlay

struct ChatOverlayView: View {
    @ObservedObject var viewModel: TelemedicineViewModel
    @State private var messageText = ""
    
    var body: some View {
        VStack(spacing: 0) {
            // Chat header
            HStack {
                Text("Chat")
                    .font(DSFonts.titleSmall)
                    .foregroundColor(.white)
                Spacer()
                Button {
                    viewModel.toggleChat()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding()
            .background(.ultraThinMaterial)
            
            // Messages
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(viewModel.chatMessages) { message in
                        ChatBubble(message: message)
                    }
                }
                .padding()
            }
            
            // Input
            HStack(spacing: 12) {
                TextField("Type a message...", text: $messageText)
                    .textFieldStyle(.roundedBorder)
                    .foregroundColor(.primary)
                
                Button {
                    guard !messageText.isEmpty else { return }
                    viewModel.sendMessage(messageText)
                    messageText = ""
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(DSColors.primary)
                }
            }
            .padding()
            .background(.ultraThinMaterial)
        }
        .frame(width: 300)
        .frame(maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .cornerRadius(16, antialiased: true)
        .padding(.trailing, 8)
        .padding(.vertical, 80)
    }
}

struct ChatBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isFromUser { Spacer() }
            
            Text(message.text)
                .font(DSFonts.bodySmall)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(message.isFromUser ? DSColors.primary : Color.gray.opacity(0.3))
                .cornerRadius(16)
            
            if !message.isFromUser { Spacer() }
        }
    }
}

// MARK: - Chat Message Model

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isFromUser: Bool
    let timestamp: Date = Date()
}

// MARK: - View Model

@MainActor
final class TelemedicineViewModel: ObservableObject {
    @Published var callState: CallState = .idle
    @Published var isMuted = false
    @Published var isCameraOn = true
    @Published var isSpeakerOn = false
    @Published var showChat = false
    @Published var chatMessages: [ChatMessage] = []
    
    private let appointment: Appointment
    private var callTimer: Task<Void, Never>?
    private var callStartTime: Date?
    
    init(appointment: Appointment) {
        self.appointment = appointment
    }
    
    func startCall() async {
        callState = .connecting
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        
        callState = .ringing
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        
        callStartTime = Date()
        startCallTimer()
    }
    
    func endCall() {
        callTimer?.cancel()
        callState = .ended(reason: "Call Ended")
    }
    
    func toggleMute() { isMuted.toggle() }
    func toggleCamera() { isCameraOn.toggle() }
    func toggleSpeaker() { isSpeakerOn.toggle() }
    func toggleChat() {
        withAnimation { showChat.toggle() }
    }
    
    func sendMessage(_ text: String) {
        chatMessages.append(ChatMessage(text: text, isFromUser: true))
        
        // Simulate auto-reply
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            chatMessages.append(ChatMessage(
                text: "Thank you for your message. I'll address that shortly.",
                isFromUser: false
            ))
        }
    }
    
    private func startCallTimer() {
        callTimer = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard let self = self, let start = self.callStartTime else { break }
                let duration = Date().timeIntervalSince(start)
                self.callState = .active(duration: duration)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    TelemedicineView(appointment: .mockAppointment)
}
