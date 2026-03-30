import Foundation
import SwiftUI
import AVKit

public struct AVPlayerViewControllerRepresentable: UIViewControllerRepresentable {
    public typealias UIViewControllerType = AVPlayerViewController
    private let player: AVPlayer

    public init(player: AVPlayer) {
        self.player = player
    }

    public func makeUIViewController(context: Context) -> AVPlayerViewController {
        let vc = AVPlayerViewController()
        vc.player = player
        vc.allowsPictureInPicturePlayback = true
        vc.updatesNowPlayingInfoCenter = true
        return vc
    }

    public func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        uiViewController.player = player
    }
}
