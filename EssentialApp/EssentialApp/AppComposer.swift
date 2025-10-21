//
//  AppComposer.swift
//  EssentialApp
//
//  Created by Claude on 21/10/2025.
//

import UIKit

/// Main composition root that orchestrates the entire app composition
/// Provides a clean separation between app initialization and scene lifecycle
/// This is the single entry point for composing the entire application
public final class AppComposer {

    // MARK: - Properties

    private let dependencies: DependencyContainer
    private let sceneFactory: FeedSceneFactory
    private let coordinator: MainNavigationCoordinator

    // MARK: - Public Properties

    public var rootViewController: UIViewController {
        return coordinator.navigationController
    }

    // MARK: - Initialization

    public init(dependencies: DependencyContainer) {
        self.dependencies = dependencies
        self.sceneFactory = FeedSceneFactory(dependencies: dependencies)
        let navigationController = UINavigationController()
        self.coordinator = MainNavigationCoordinator(
            navigationController: navigationController,
            sceneFactory: sceneFactory
        )
    }

    // MARK: - Composition

    /// Starts the application flow by configuring the coordinator
    public func start() {
        coordinator.start()
    }

    // MARK: - Lifecycle Management

    /// Validates cached data when app goes to background
    /// Should be called from SceneDelegate lifecycle methods
    public func validateCacheOnBackground() {
        dependencies.validateCache { _ in }
    }

    // MARK: - Factory Method

    /// Creates the complete app composition with production dependencies
    /// This is the main entry point for the app
    /// - Returns: Fully configured AppComposer ready to be used
    public static func makeProduction() -> AppComposer {
        let dependencies = DependencyContainer.makeProduction()
        return AppComposer(dependencies: dependencies)
    }
}
