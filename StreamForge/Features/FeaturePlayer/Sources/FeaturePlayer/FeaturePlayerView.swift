import SwiftUI
import SFData
import SFPlayer

public struct FeaturePlayerView: View {
    @State private var items: [MediaItem] = []
    @State private var isLoading = false

    public init() {}

    public var body: some View {
        VStack(alignment: .leading) {
            Text("Feature Player").font(.largeTitle).padding()
            if isLoading { ProgressView().frame(maxWidth: .infinity, alignment: .center) }
            if let first = items.first {
                PlayerView()
                    .task {
                        // load the first item's URL if present
                        if let url = first.trailerURL { try? await PlayerViewModel().load(url: url) }
                    }
                    .padding()
            }
            Spacer()
        }
        .task {
            isLoading = true
            let client = APIClient()
            let list = try? await client.fetchSampleMediaList()
            items = list ?? []
            isLoading = false
        }
    }
}
