import SwiftUI
import AVFoundation
import SFDesignSystem
import SFCore

public struct PlayerView: View {
    @StateObject var vm: PlayerViewModel
    private let player: AVPlayer

    public init(vm: PlayerViewModel = PlayerViewModel()) {
        _vm = StateObject(wrappedValue: vm)
        self.player = vm.wrapper.player
    }

    public var body: some View {
        VStack {
            AVPlayerViewControllerRepresentable(player: player)
                .frame(height: 280)
                .cornerRadius(12)
            HStack {
                Button(action: { vm.playPause() }) {
                    Image(systemName: vm.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title)
                }
                Spacer()
                Text("\(Int(vm.position)) / \(Int(vm.duration))")
                    .font(.caption)
            }
            .padding()
        }
        .background(Color.sfBackground)
    }
}
