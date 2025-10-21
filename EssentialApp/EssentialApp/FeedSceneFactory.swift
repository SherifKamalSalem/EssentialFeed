//
//  FeedSceneFactory.swift
//  EssentialApp
//
//  Created by Claude on 21/10/2025.
//

import UIKit
import EssentialFeed
import EssentialFeediOS

/// Factory responsible for creating feed scenes with proper dependency injection
/// Separates scene composition from business logic and navigation
public final class FeedSceneFactory {

    // MARK: - Properties

    private let dependencies: DependencyContainer

    // MARK: - Initialization

    public init(dependencies: DependencyContainer) {
        self.dependencies = dependencies
    }

    // MARK: - Scene Creation

    /// Creates a fully composed feed view controller with all dependencies injected
    /// - Returns: Configured FeedViewController ready to display
    public func makeFeedScene() -> FeedViewController {
        return FeedUIComposer.feedComposedWith(
            feedLoader: dependencies.feedLoader,
            imageLoader: dependencies.imageLoader
        )
    }

    // MARK: - Future Scene Factory Methods
    // Add factory methods here for creating other scenes
    // Example:
    // public func makeFeedDetailScene(for feedImage: FeedImage) -> FeedDetailViewController {
    //     return FeedDetailViewController(feedImage: feedImage, imageLoader: dependencies.imageLoader)
    // }
}
