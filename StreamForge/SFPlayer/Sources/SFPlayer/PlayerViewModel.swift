import Foundation
import Combine
import AVFoundation
import SFCore

public final class PlayerViewModel: ObservableObject {
    @Published public private(set) var isPlaying: Bool = false
    @Published public private(set) var position: Double = 0
    @Published public private(set) var duration: Double = 0

    private let wrapper: AVPlayerWrapper
    private var cancellables = Set<AnyCancellable>()

    public init(wrapper: AVPlayerWrapper = AVPlayerWrapper()) {
        self.wrapper = wrapper
        observe()
    }

    private func observe() {
        wrapper.$isPlaying
            .receive(on: DispatchQueue.main)
            .assign(to: \PlayerViewModel.isPlaying, on: self)
            .store(in: &cancellables)

        wrapper.$currentTime
            .map { CMTimeGetSeconds($0) }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] s in self?.position = s }
            .store(in: &cancellables)

        wrapper.$duration
            .map { CMTimeGetSeconds($0) }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] s in self?.duration = s }
            .store(in: &cancellables)
    }

    public func load(url: URL) async throws {
        try await wrapper.load(url: url)
    }

    public func playPause() {
        if isPlaying { wrapper.pause() } else { wrapper.play() }
    }

    public func seek(to seconds: Double) async { await wrapper.seek(to: seconds) }
}
