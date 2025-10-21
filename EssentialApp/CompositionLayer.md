# Composition Layer Architecture

## Overview

The composition layer provides a clean separation of concerns for dependency injection and navigation in the EssentialFeed app. It decouples the app's modules and makes the codebase more maintainable, testable, and extensible.

## Architecture Components

### 1. DependencyContainer (`DependencyContainer.swift`)

**Purpose**: Centralized dependency management container

**Responsibilities**:
- Creates and manages all core dependencies (HTTP client, data store)
- Composes complex dependencies using decorators and composites
- Provides lazy initialization for expensive resources
- Exposes a factory method for production configuration

**Key Features**:
```swift
public final class DependencyContainer {
    // Core dependencies
    public let httpClient: HTTPClient
    public let store: FeedStore & FeedImageDataStore

    // Composed loaders with caching and fallback strategies
    public lazy var feedLoader: FeedLoader { ... }
    public lazy var imageLoader: FeedImageDataLoader { ... }

    // Production factory
    public static func makeProduction() -> DependencyContainer
}
```

**Benefits**:
- Single source of truth for dependencies
- Easy to create different configurations (production, testing, preview)
- Dependencies are explicit and traceable

---

### 2. FeedSceneFactory (`FeedSceneFactory.swift`)

**Purpose**: Factory for creating view controllers with injected dependencies

**Responsibilities**:
- Creates fully configured view controllers
- Injects dependencies into scenes
- Separates scene composition from business logic

**Key Features**:
```swift
public final class FeedSceneFactory {
    public func makeFeedScene() -> FeedViewController
    // Future: makeFeedDetailScene(), makeSettingsScene(), etc.
}
```

**Benefits**:
- View controllers don't create their own dependencies
- Easy to create different scene configurations for testing
- Extensible for adding new scenes

---

### 3. NavigationCoordinator (`NavigationCoordinator.swift`)

**Purpose**: Manages navigation flow and screen transitions

**Responsibilities**:
- Controls the navigation stack
- Handles screen presentation and dismissal
- Decouples navigation logic from view controllers

**Key Features**:
```swift
public protocol Coordinator: AnyObject {
    var navigationController: UINavigationController { get }
    func start()
}

public final class MainNavigationCoordinator: Coordinator {
    public func start()
    // Future: showFeedDetail(), showSettings(), etc.
}
```

**Benefits**:
- View controllers don't handle navigation
- Navigation flow is centralized and testable
- Easy to modify navigation patterns
- Supports deep linking and complex navigation flows

---

### 4. AppComposer (`AppComposer.swift`)

**Purpose**: Main composition root that orchestrates the entire app

**Responsibilities**:
- Combines all composition components
- Provides the root view controller
- Manages app-level lifecycle events
- Serves as the single entry point for app composition

**Key Features**:
```swift
public final class AppComposer {
    public var rootViewController: UIViewController { ... }
    public func start()
    public func validateCacheOnBackground()
    public static func makeProduction() -> AppComposer
}
```

**Benefits**:
- SceneDelegate becomes thin and focused
- Easy to swap entire app configurations
- Supports dependency injection for testing
- Clear separation between composition and lifecycle

---

## Architecture Diagram

```
┌─────────────────────────────────────────────────────┐
│                  SceneDelegate                       │
│  (Minimal - only handles lifecycle)                  │
└───────────────────┬─────────────────────────────────┘
                    │
                    │ uses
                    ▼
        ┌───────────────────────┐
        │     AppComposer       │
        │  (Composition Root)   │
        └───────┬───────────────┘
                │
        ┌───────┴────────┐
        │                │
        ▼                ▼
┌──────────────┐  ┌──────────────────┐
│ Dependency   │  │  Navigation      │
│ Container    │  │  Coordinator     │
│              │  │                  │
│ - httpClient │  │ - navigationCtrl │
│ - store      │  │ - sceneFactory   │
│ - feedLoader │  │ - start()        │
│ - imageLoader│  └──────────────────┘
└──────┬───────┘           │
       │                   │ uses
       │                   ▼
       │          ┌─────────────────┐
       │          │ FeedSceneFactory│
       │          │                 │
       └─────────>│ - makeFeedScene │
                  └────────┬────────┘
                           │
                           │ creates
                           ▼
                  ┌─────────────────┐
                  │FeedViewController│
                  │  (Fully Composed)│
                  └─────────────────┘
```

---

## Composition Strategies Used

### 1. Decorator Pattern
Used for adding behavior without modifying core classes:
- `FeedLoaderCacheDecorator` - Adds caching to feed loading
- `FeedImageDataLoaderCacheDecorator` - Adds caching to image loading
- `MainQueueDispatchDecorator` - Ensures main thread execution

### 2. Composite Pattern
Used for fallback chains and resilience:
- `FeedLoaderWithFallbackComposite` - Try remote, fallback to cache
- `FeedImageDataLoaderWithFallbackComposite` - Try cache, fallback to remote

### 3. Factory Pattern
Used for creating complex object graphs:
- `FeedSceneFactory` - Creates view controllers
- `DependencyContainer.makeProduction()` - Creates production dependencies
- `AppComposer.makeProduction()` - Creates production app composition

### 4. Coordinator Pattern
Used for navigation management:
- `MainNavigationCoordinator` - Manages app navigation flow

### 5. Dependency Injection
All dependencies are injected through constructors:
- No singletons or global state
- All dependencies explicit and testable
- Easy to create different configurations

---

## Benefits of This Architecture

### 1. **Decoupling**
- Modules don't know about each other's implementations
- Dependencies flow inward (Dependency Inversion Principle)
- View controllers are lightweight and focused

### 2. **Testability**
- Easy to inject test doubles
- Each component can be tested in isolation
- No need to mock singletons or global state

### 3. **Maintainability**
- Clear separation of concerns
- Single Responsibility Principle
- Easy to locate and modify behavior

### 4. **Extensibility**
- Easy to add new screens (add methods to SceneFactory)
- Easy to add new navigation flows (extend Coordinator)
- Easy to swap implementations (inject different dependencies)

### 5. **Reusability**
- Components can be reused in different contexts
- Same composition layer can support multiple apps
- Easy to create variations (preview, testing, production)

---

## Usage Examples

### Production Usage

```swift
// In SceneDelegate
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private lazy var appComposer = AppComposer.makeProduction()

    func configureWindow() {
        appComposer.start()
        window?.rootViewController = appComposer.rootViewController
    }
}
```

### Testing Usage

```swift
// In tests
func test_feedScene_loadsDataCorrectly() {
    let httpClientSpy = HTTPClientSpy()
    let storeSpy = FeedStoreSpy()
    let dependencies = DependencyContainer(
        httpClient: httpClientSpy,
        store: storeSpy
    )
    let appComposer = AppComposer(dependencies: dependencies)

    // Test with injected test doubles
}
```

### Preview Usage (SwiftUI)

```swift
// In SwiftUI previews
struct FeedView_Previews: PreviewProvider {
    static var previews: some View {
        let dependencies = DependencyContainer(
            httpClient: PreviewHTTPClient(),
            store: PreviewStore()
        )
        let factory = FeedSceneFactory(dependencies: dependencies)
        return FeedViewControllerRepresentable(
            viewController: factory.makeFeedScene()
        )
    }
}
```

---

## Future Extensions

### Adding New Scenes

```swift
// In FeedSceneFactory
public func makeFeedDetailScene(for feedImage: FeedImage) -> FeedDetailViewController {
    return FeedDetailViewController(
        feedImage: feedImage,
        imageLoader: dependencies.imageLoader
    )
}
```

### Adding Navigation

```swift
// In MainNavigationCoordinator
public func showFeedDetail(for feedImage: FeedImage) {
    let detailViewController = sceneFactory.makeFeedDetailScene(for: feedImage)
    navigationController.pushViewController(detailViewController, animated: true)
}
```

### Adding New Dependencies

```swift
// In DependencyContainer
public lazy var analyticsService: AnalyticsService = {
    return ProductionAnalyticsService(httpClient: httpClient)
}()
```

---

## Design Principles Applied

1. **SOLID Principles**
   - Single Responsibility: Each component has one clear purpose
   - Open/Closed: Easy to extend, hard to break existing code
   - Liskov Substitution: Dependencies use protocols
   - Interface Segregation: Focused protocols
   - Dependency Inversion: Depend on abstractions, not concretions

2. **Composition Over Inheritance**
   - Uses decorators and composites instead of subclassing
   - Flexible behavior composition

3. **Dependency Injection**
   - All dependencies explicitly injected
   - No hidden dependencies or global state

4. **Separation of Concerns**
   - Composition separate from business logic
   - Navigation separate from view controllers
   - Dependency management separate from usage

---

## File Locations

- `/EssentialApp/EssentialApp/DependencyContainer.swift`
- `/EssentialApp/EssentialApp/FeedSceneFactory.swift`
- `/EssentialApp/EssentialApp/NavigationCoordinator.swift`
- `/EssentialApp/EssentialApp/AppComposer.swift`
- `/EssentialApp/EssentialApp/SceneDelegate.swift` (refactored)
- `/EssentialApp/EssentialAppTests/CompositionLayerTests.swift` (tests)
