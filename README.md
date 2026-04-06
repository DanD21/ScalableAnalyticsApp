# ScalableAnalyticsApp

A SwiftUI app showcasing a typed analytics layer, PII protection, and a cached news feed. The analytics layer supports Firebase, while the sample app runs with console logging by default.

Built with Swift 6, SwiftUI, SwiftData. Targets iOS 17+.

## Architecture

The app follows Stateful MVVM with unidirectional data flow:

- Each ViewModel has a `State` struct and an `Action` enum
- All state mutations happen inside `send(_ action:)`
- Analytics events are logged exclusively within `send()` — nowhere else
- Views dispatch actions, they never touch state directly
- ViewModels are `@MainActor`-isolated — state mutations are thread-safe by the type system

```
View → send(Action) → State mutation + Analytics → View updates
```

The structure keeps analytics, networking, storage, and presentation concerns clearly separated and scales as new screens, events, or providers are added.

## Key Design Decisions

- Analytics is abstracted via protocol to ensure testability and provider independence
- Events are type-safe to eliminate runtime errors and enforce schema consistency
- PII is avoided by design, with sanitization as a fallback
- Local caching uses stale-while-revalidate for optimal UX
- Liked state is persisted within the cached entity to maintain a single source of truth

## Project Structure

App/
- App entry point and dependency container

Core/
- Analytics (typed events, services, PII handling)
- Networking (API client)
- Storage (SwiftData cache)

Features/
- Posts (list, repository, ViewModel)
- PostDetail (detail screen)

## Analytics

The analytics layer sits behind a protocol, so the ViewModels do not depend on Firebase directly.

### No magic strings

All events and parameters live in `AnalyticsSchema.swift` as enums. ViewModels use typed static factories:

```swift
analyticsService.log(.postSelected(postID: post.id, postTitle: post.title))
analyticsService.log(.screenView(screenName: .postDetail))
analyticsService.log(.postLiked(postID: state.post.id))
```

### Tracked events

| Event | Parameters | When |
|-------|-----------|------|
| `post_selected` | `post_id`, `post_title` | User taps a post in the list |
| `screen_view` | `screen_name` | Post detail screen opens (once per visit) |
| `post_liked` | `post_id` | User likes a post |
| `post_unliked` | `post_id` | User unlikes a post |

### PII Protection

The analytics system is designed to avoid sending any personally identifiable information (PII).

Only non-sensitive fields (e.g. post IDs, titles) are included in events.
As a safety measure, all string parameters pass through a sanitizer that hashes potential sensitive patterns (e.g. emails, phone numbers).

This ensures:
- No cleartext PII is sent
- Accidental leaks are mitigated defensively
- Hashed values remain deterministic for correlation if needed

## Networking & Caching

The app fetches posts from `https://jsonplaceholder.typicode.com/posts` using async/await.

**Caching strategy — stale-while-revalidate:**

1. On launch, cached posts are shown immediately (no loading spinner)
2. A background network request fetches fresh data
3. The list updates silently when new data arrives
4. If network fails, cached data stays — no error shown to the user
5. Pull-to-refresh forces a network fetch and cancels any in-flight request

Each load cancels the previous `Task`, so a slow earlier request can never overwrite a newer result.

Liked posts are persisted via SwiftData (`isLiked` flag on the cached entity). Likes survive app restarts and data refreshes. The like toggle follows a **persist-first** strategy: the UI and analytics only update after the write succeeds, keeping state, storage, and analytics consistent.

## Firebase Setup

The app ships with `ConsoleAnalyticsService` (default implementation for development and testing, prints events to console). To switch to Firebase:

1. Add Firebase SDK via SPM
2. Drop in `GoogleService-Info.plist`
3. Call `FirebaseApp.configure()` in the App init
4. Swap `ConsoleAnalyticsService()` → `FirebaseAnalyticsService()` in `AppContainer.swift`

That's it — everything else (schema, sanitization, typed events) stays the same.

## Testing

Tests use the Swift Testing framework with protocol-based dependency injection.

PostsViewModelTests use a controllable mock refresh gate to verify cache and revalidation behavior deterministically.

What's covered:
- Event raw values and factory correctness
- PII sanitization (emails, phones) and SHA-256 hashing
- ViewModel analytics logging (correct events with correct parameters)
- Screen view fires only once per detail visit
- Like/unlike toggle with cache persistence
- Like toggle does nothing (no UI change, no analytics) when persistence fails
- Cache store: save, load, merge, stale removal, like persistence across refreshes

All dependencies are injected via protocols, so tests never hit the network or real SwiftData store.
