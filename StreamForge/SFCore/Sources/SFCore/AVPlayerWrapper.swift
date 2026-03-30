import Foundation
import AVFoundation
import Combine
import SwiftUI

@available(iOS 13.0, macOS 10.15, *)
public final class AVPlayerWrapper: ObservableObject {
    @Published public private(set) var isPlaying: Bool = false
    @Published public private(set) var currentTime: CMTime = .zero
    @Published public private(set) var duration: CMTime = .zero

    public let player: AVPlayer
    private var timeObserverToken: Any?
    private var cancellables = Set<AnyCancellable>()

    public init(player: AVPlayer = AVPlayer()) {
        self.player = player
        observePlayer()
    }

    deinit {
        if let token = timeObserverToken {
            player.removeTimeObserver(token)
        }
    }

    private func observePlayer() {
        // Observe periodic time
        let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            self.currentTime = time
            if let duration = self.player.currentItem?.duration {
                self.duration = duration
            }
        }

        // Observe status
        // Fallback: observe timeControlStatus via KVO publisher for compatibility
        if #available(iOS 13.0, macOS 10.15, *) {
            player.publisher(for: \AVPlayer.timeControlStatus)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] status in
                    guard let self = self else { return }
                    self.isPlaying = (status == .playing)
                }
                .store(in: &cancellables)
        }
    }

    public func load(url: URL) async throws {
        let asset = AVURLAsset(url: url)
        let item = AVPlayerItem(asset: asset)
        if #available(iOS 13.0, macOS 10.15, *) {
            await MainActor.run {
                self.player.replaceCurrentItem(with: item)
            }
        } else {
            self.player.replaceCurrentItem(with: item)
        }
        // preload duration where available
        if #available(iOS 15.0, macOS 12.0, *) {
            try await asset.load(.duration)
            if #available(iOS 13.0, macOS 10.15, *) {
                await MainActor.run { self.duration = asset.duration }
            } else {
                self.duration = asset.duration
            }
        }
    }

    public func play() {
        player.play()
    }

    public func pause() {
        player.pause()
    }

    public func seek(to seconds: Double) async {
        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        if #available(iOS 13.0, macOS 10.15, *) {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                player.seek(to: time) { _ in continuation.resume() }
            }
        } else {
            // Use completion-handler API on older platforms
            player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero) { _ in }
        }
    }
}
