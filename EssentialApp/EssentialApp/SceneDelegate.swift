//
//  SceneDelegate.swift
//  EssentialApp
//
//  Created by sherif kamal on 26/08/2021.
//

import UIKit
import EssentialFeed

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    // Composition layer - single source of truth for app composition
    private lazy var appComposer: AppComposer = {
        AppComposer.makeProduction()
    }()

    // MARK: - Testing Support
    // Allows dependency injection for testing
    convenience init(appComposer: AppComposer) {
        self.init()
        self.appComposer = appComposer
    }

    // MARK: - Scene Lifecycle

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let _ = (scene as? UIWindowScene) else { return }

        configureWindow()
    }

    func configureWindow() {
        appComposer.start()
        window?.rootViewController = appComposer.rootViewController
    }

    func sceneWillResignActive(_ scene: UIScene) {
        appComposer.validateCacheOnBackground()
    }
}
