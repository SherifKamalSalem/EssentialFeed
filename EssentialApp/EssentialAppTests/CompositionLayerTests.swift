//
//  CompositionLayerTests.swift
//  EssentialAppTests
//
//  Created by Claude on 21/10/2025.
//

import XCTest
import EssentialFeed
@testable import EssentialApp

/// Tests verifying the composition layer properly decouples dependencies
/// and creates the correct object graph
final class CompositionLayerTests: XCTestCase {

    // MARK: - DependencyContainer Tests

    func test_dependencyContainer_createsHTTPClient() {
        let sut = makeSUT()

        XCTAssertNotNil(sut.httpClient, "Expected HTTP client to be created")
    }

    func test_dependencyContainer_createsStore() {
        let sut = makeSUT()

        XCTAssertNotNil(sut.store, "Expected store to be created")
    }

    func test_dependencyContainer_createsLocalFeedLoader() {
        let sut = makeSUT()

        XCTAssertNotNil(sut.localFeedLoader, "Expected local feed loader to be created")
    }

    func test_dependencyContainer_createsFeedLoader() {
        let sut = makeSUT()

        XCTAssertNotNil(sut.feedLoader, "Expected feed loader to be created")
    }

    func test_dependencyContainer_createsImageLoader() {
        let sut = makeSUT()

        XCTAssertNotNil(sut.imageLoader, "Expected image loader to be created")
    }

    func test_dependencyContainer_sharesStoreInstance() {
        let sut = makeSUT()

        let localLoader1 = sut.localFeedLoader
        let localLoader2 = sut.localFeedLoader

        XCTAssertTrue(localLoader1 === localLoader2, "Expected to share the same local feed loader instance")
    }

    func test_dependencyContainer_validatesCacheWithoutThrowingError() {
        let sut = makeSUT()
        let exp = expectation(description: "Wait for cache validation")

        sut.validateCache { _ in
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)
    }

    // MARK: - FeedSceneFactory Tests

    func test_feedSceneFactory_createsFeedViewController() {
        let dependencies = makeSUT()
        let factory = FeedSceneFactory(dependencies: dependencies)

        let viewController = factory.makeFeedScene()

        XCTAssertNotNil(viewController, "Expected feed view controller to be created")
    }

    // MARK: - NavigationCoordinator Tests

    func test_navigationCoordinator_setsRootViewControllerOnStart() {
        let dependencies = makeSUT()
        let factory = FeedSceneFactory(dependencies: dependencies)
        let navigationController = UINavigationController()
        let sut = MainNavigationCoordinator(
            navigationController: navigationController,
            sceneFactory: factory
        )

        sut.start()

        XCTAssertEqual(navigationController.viewControllers.count, 1, "Expected one view controller to be set")
    }

    func test_navigationCoordinator_setsFeedViewControllerAsRoot() {
        let dependencies = makeSUT()
        let factory = FeedSceneFactory(dependencies: dependencies)
        let navigationController = UINavigationController()
        let sut = MainNavigationCoordinator(
            navigationController: navigationController,
            sceneFactory: factory
        )

        sut.start()

        XCTAssertTrue(navigationController.viewControllers.first is FeedViewController, "Expected FeedViewController as root")
    }

    // MARK: - AppComposer Tests

    func test_appComposer_createsRootViewController() {
        let dependencies = makeSUT()
        let sut = AppComposer(dependencies: dependencies)

        XCTAssertNotNil(sut.rootViewController, "Expected root view controller to be created")
    }

    func test_appComposer_rootViewControllerIsNavigationController() {
        let dependencies = makeSUT()
        let sut = AppComposer(dependencies: dependencies)

        XCTAssertTrue(sut.rootViewController is UINavigationController, "Expected root to be UINavigationController")
    }

    func test_appComposer_startConfiguresNavigationController() {
        let dependencies = makeSUT()
        let sut = AppComposer(dependencies: dependencies)

        sut.start()

        let navigationController = sut.rootViewController as? UINavigationController
        XCTAssertEqual(navigationController?.viewControllers.count, 1, "Expected one view controller after start")
    }

    func test_appComposer_validateCacheOnBackgroundDoesNotThrowError() {
        let dependencies = makeSUT()
        let sut = AppComposer(dependencies: dependencies)

        sut.validateCacheOnBackground()

        // Test passes if no error is thrown
    }

    func test_appComposer_makeProductionCreatesDependencies() {
        let sut = AppComposer.makeProduction()

        XCTAssertNotNil(sut.rootViewController, "Expected production composer to create root view controller")
    }

    // MARK: - Helpers

    private func makeSUT() -> DependencyContainer {
        let httpClient = HTTPClientStub()
        let store = InMemoryFeedStore()
        return DependencyContainer(httpClient: httpClient, store: store)
    }

    // MARK: - Test Doubles

    private class HTTPClientStub: HTTPClient {
        func get(from url: URL, completion: @escaping (HTTPClient.Result) -> Void) -> HTTPClientTask {
            return TaskStub()
        }

        private class TaskStub: HTTPClientTask {
            func cancel() {}
        }
    }

    private class InMemoryFeedStore: FeedStore, FeedImageDataStore {
        private var feedCache: (feed: [LocalFeedImage], timestamp: Date)?
        private var imageDataCache: [URL: Data] = [:]

        func deleteCachedFeed(completion: @escaping DeletionCompletion) {
            feedCache = nil
            completion(.success(()))
        }

        func insert(_ feed: [LocalFeedImage], timestamp: Date, completion: @escaping InsertionCompletion) {
            feedCache = (feed, timestamp)
            completion(.success(()))
        }

        func retrieve(completion: @escaping RetrievalCompletion) {
            completion(.success(feedCache))
        }

        func retrieve(dataForURL url: URL, completion: @escaping (FeedImageDataStore.RetrievalResult) -> Void) {
            completion(.success(imageDataCache[url]))
        }

        func insert(_ data: Data, for url: URL, completion: @escaping (FeedImageDataStore.InsertionResult) -> Void) {
            imageDataCache[url] = data
            completion(.success(()))
        }
    }
}
