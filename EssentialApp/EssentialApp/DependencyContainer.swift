//
//  DependencyContainer.swift
//  EssentialApp
//
//  Created by Claude on 21/10/2025.
//

import Foundation
import EssentialFeed

/// Centralized dependency container managing all core dependencies
/// Follows Dependency Injection pattern for loose coupling
public final class DependencyContainer {

    // MARK: - Core Dependencies

    public let httpClient: HTTPClient
    public let store: FeedStore & FeedImageDataStore

    // MARK: - Lazy Loaders

    public lazy var localFeedLoader: LocalFeedLoader = {
        LocalFeedLoader(store: store, currentDate: Date.init)
    }()

    public lazy var remoteFeedLoader: FeedLoader = {
        let remoteURL = URL(string: "https://static1.squarespace.com/static/5891c5b8d1758ec68ef5dbc2/t/5db4155a4fbade21d17ecd28/1572083034355/essential_app_feed.json")!
        return RemoteFeedLoader(url: remoteURL, client: httpClient)
    }()

    public lazy var remoteImageLoader: FeedImageDataLoader = {
        RemoteFeedImageDataLoader(client: httpClient)
    }()

    public lazy var localImageLoader: FeedImageDataLoader = {
        LocalFeedImageDataLoader(store: store)
    }()

    // MARK: - Composed Loaders with Fallback & Caching

    public lazy var feedLoader: FeedLoader = {
        FeedLoaderWithFallbackComposite(
            primary: FeedLoaderCacheDecorator(
                decoratee: remoteFeedLoader,
                cache: localFeedLoader
            ),
            fallback: localFeedLoader
        )
    }()

    public lazy var imageLoader: FeedImageDataLoader = {
        FeedImageDataLoaderWithFallbackComposite(
            primary: localImageLoader,
            fallback: FeedImageDataLoaderCacheDecorator(
                decoratee: remoteImageLoader,
                cache: localImageLoader
            )
        )
    }()

    // MARK: - Initialization

    public init(httpClient: HTTPClient, store: FeedStore & FeedImageDataStore) {
        self.httpClient = httpClient
        self.store = store
    }

    // MARK: - Factory Method for Production

    public static func makeProduction() -> DependencyContainer {
        let httpClient = URLSessionHTTPClient(session: URLSession(configuration: .ephemeral))
        let store = try! CoreDataFeedStore(
            storeURL: NSPersistentContainer
                .defaultDirectoryURL()
                .appendingPathComponent("feed-store.sqlite")
        )
        return DependencyContainer(httpClient: httpClient, store: store)
    }

    // MARK: - Cache Management

    public func validateCache(completion: @escaping (LocalFeedLoader.ValidationResult) -> Void) {
        localFeedLoader.validateCache(completion: completion)
    }
}
