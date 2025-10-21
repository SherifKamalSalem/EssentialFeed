//
//  NavigationCoordinator.swift
//  EssentialApp
//
//  Created by Claude on 21/10/2025.
//

import UIKit

/// Protocol defining navigation coordinator responsibilities
/// Allows for different navigation flows and testing
public protocol Coordinator: AnyObject {
    var navigationController: UINavigationController { get }
    func start()
}

/// Main navigation coordinator handling app-wide navigation flow
/// Follows Coordinator pattern to decouple navigation from view controllers
public final class MainNavigationCoordinator: Coordinator {

    // MARK: - Properties

    public let navigationController: UINavigationController
    private let sceneFactory: FeedSceneFactory

    // MARK: - Initialization

    public init(
        navigationController: UINavigationController,
        sceneFactory: FeedSceneFactory
    ) {
        self.navigationController = navigationController
        self.sceneFactory = sceneFactory
    }

    // MARK: - Coordinator

    public func start() {
        showFeedScene()
    }

    // MARK: - Navigation Methods

    private func showFeedScene() {
        let feedViewController = sceneFactory.makeFeedScene()
        navigationController.setViewControllers([feedViewController], animated: false)
    }

    // MARK: - Future Navigation Methods
    // Add methods here for navigating to other screens
    // Example:
    // public func showFeedDetail(for feedImage: FeedImage) {
    //     let detailViewController = sceneFactory.makeFeedDetailScene(for: feedImage)
    //     navigationController.pushViewController(detailViewController, animated: true)
    // }
}
