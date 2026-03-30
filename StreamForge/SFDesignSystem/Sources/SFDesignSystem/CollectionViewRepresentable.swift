import Foundation
import SwiftUI
import UIKit

public struct CollectionViewRepresentable<Cell: UICollectionViewCell>: UIViewRepresentable {
    public typealias UIViewType = UICollectionView
    private let configureCell: (UICollectionView, IndexPath) -> Cell
    private let numberOfItems: () -> Int

    public init(numberOfItems: @escaping () -> Int, configureCell: @escaping (UICollectionView, IndexPath) -> Cell) {
        self.numberOfItems = numberOfItems
        self.configureCell = configureCell
    }

    public func makeUIView(context: Context) -> UICollectionView {
        let layout = UICollectionViewCompositionalLayout { sectionIndex, environment in
            let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(0.3), heightDimension: .fractionalHeight(1.0))
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            item.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)
            let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(160))
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            section.orthogonalScrollingBehavior = .continuous
            return section
        }
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cell")
        cv.dataSource = context.coordinator
        return cv
    }

    public func updateUIView(_ uiView: UICollectionView, context: Context) {
        uiView.reloadData()
    }

    public func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    public class Coordinator: NSObject, UICollectionViewDataSource {
        let parent: CollectionViewRepresentable
        init(parent: CollectionViewRepresentable) { self.parent = parent }
        public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            parent.numberOfItems()
        }
        public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            return parent.configureCell(collectionView, indexPath)
        }
    }
}
