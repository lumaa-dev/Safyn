<div align="center">
    <img src="./.github/assets/SafynBg.png" width=200 />
    <hr />
</div>

**Safyn** - A Swift client for the [Nafyn API](https://github.com/lumaa-dev/nafyn) — self-hosted music library and Soulseek-download control, for iOS, macOS, tvOS, and visionOS.

> [Documentation](https://lumaa-dev.github.io/Safyn/documentation/safyn/)

## Installation

Add Safyn as a dependency in your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/lumaa-dev/Safyn", from: "1.0.0"),
],
```

Or in Xcode: **File → Add Package Dependencies…** and paste the repository URL.

## Quick start

```swift
import Safyn

// Nafyn is self-hosted, so validate the server's URL before doing anything else.
let instance = try await NafynInstance.connect(appName: "MyApp", to: URL(string: "http://192.168.1.138:3000")!)
let server = NafynServer(instance: instance)

// Log in and store the session token.
let auth: AuthResponse = try await server.send(Auth.login(username: "me", password: "hunter2"))
server.authToken = auth.token

// Call any endpoint by sending its case.
let album: AlbumDetail = try await server.send(Album.get(aid: "b84ee12a-09ef-421b-82de-0441a926375b"))
```

Every endpoint is grouped into an `enum` matching its Nafyn API category: ``Album``, ``Artist``, ``Auth``, ``Content``, ``Import``, ``Insights``, ``Library``, ``Pins``, ``Playlist``, ``Recommendations``, ``Request``, ``Search``, ``Settings``, ``Subscriptions``, ``Track``, ``User``, ``Users``, ``Version``.

Plain `http://` connections are only allowed to local/private hosts (`localhost`, loopback addresses, RFC 1918 private ranges, `.local` hosts) — anything else needs `https://`.

## Debugging

```swift
server.debugLoggingEnabled = true          // logs every request/response via os.Logger
```

See the [Debugging Requests](https://lumaa-dev.github.io/Safyn/documentation/safyn/debuggingrequests) article for more.

## Testing

`Tests/SafynTests` contains real integration tests (no mocking) against `http://localhost:3000/`
(see `TestSupport.swift`). They'll fail until you point that URL at a running Nafyn server — run them
from Xcode once you have one.

Offline tests need no server and must always pass:

```bash
swift test --filter "OfflineTests|DownloadSocketTests|NafynInstanceTests/reject"
```

`OfflineTests` checks endpoint paths, methods and query items, plus decoding of response models.

## Live download progress

Use ``NafynServer/downloadSocket(requestId:)`` to open a WebSocket to `/ws/downloads` and stream
``DownloadProgressEvent``s for a request in progress:

```swift
let socket = try server.downloadSocket(requestId: request.id)
socket.onEvent = { event in
    // update UI: event.stage, event.bytesDownloaded, event.totalBytes, ...
}
socket.connect()
// ...
socket.disconnect()
```

## Remote control (Nafyn Unity)

Use ``NafynServer/unitySocket()`` to open `/ws/unity` and remote-control playback. One device is the *master*
(plays audio and publishes state); the others are *slaves* (render state and send commands). Events arrive as
``UnityEvent``s, and commands are sent as ``UnityCommand``s:

```swift
let unity = try server.unitySocket()
unity.onEvent = { event in /* render state, or handle an incoming command as master */ }
unity.connect()
unity.send(.togglePlay)
```

The socket answers the server's `ping` itself. A third-party master must play audio on its own; the server
only relays state. The per-user Unity toggle (``User/unitySettings``, ``User/updateUnitySettings(enabled:)``)
is not enforced server-side, so clients must check it before connecting. See the
[Remote control with Unity](https://lumaa-dev.github.io/Safyn/documentation/safyn/remotecontrolwithunity) article.

## Recommendations

``Recommendations`` powers the Discover page and personalized mixes. ``Recommendations/home(device:tzOffsetMinutes:)``
returns shelves of ranked cards. Each call is a new ranking decision, so report what the person does with a card
through ``Recommendations/feedback(decisionId:slot:event:msPlayed:)`` using the shelf's `decisionId` and the card's `slot`.

Personalization is on by default and each user can turn it off with ``Recommendations/updateSettings(enabled:)``.
While it is off, every other recommendation endpoint answers `403`; a server with the recommender disabled answers `404`.

## Listening insights

``Insights`` covers listening history and statistics: ``Insights/compareYears(years:)`` for year-over-year totals,
``Insights/monthly(month:)``, ``Insights/weekly(week:)``, ``Insights/yearly(year:)``, and ``Insights/top(type:period:week:month:year:)``
for ranked artists, albums and tracks. Play events are sent with ``Insights/ingestEvents(events:token:)``, which is
idempotent, so flushes can be retried safely. Events are discarded when the user's listening history setting is off.

Year-end reels and Replay Mixes are available through ``Insights/reel(year:)`` and ``Insights/replayMix``, and the full
data export through ``Insights/export``, which returns raw `Data` and must be sent with ``NafynServer/sendRaw(_:)``.

## Pins and release subscriptions

- ``Pins`` lets a user pin albums, playlists and tracks (``Pins/pin(kind:refId:)``, ``Pins/unpin(kind:refId:)``,
  ``Pins/list``). Pinning is idempotent, and a 404 means the target is not visible to the caller.
- ``Subscriptions`` follows unreleased albums and tracks. ``Subscriptions/create(id:type:timezone:)`` notifies the
  user at local midnight on the release date, and Apple devices get a countdown Live Activity three hours before.
  Already-released media is refused with a `409`, so request it instead.

## Lyrics

``Library/lyrics(id:)`` returns a track's lyrics parsed server-side from every supported format. Each line carries
millisecond timings, and syllable or word timing where the source has it. Shift every time by the lyrics' `offsetMs`
before matching it against the playback position. The offset is set with ``Library/setLyricsOffset(id:offsetMs:)``. Lyrics can be uploaded with ``Library/setLyrics(id:content:format:)``
as plain text or LRC.

## Known limitations

- `StorageInfo.UserUsage`'s fields beyond `userId` are inferred, not spec-confirmed by the OpenAPI schema.
- Several paginated list endpoints (``Library/albums(limit:offset:query:sort:)``, ``Library/tracks(limit:offset:query:sort:)``,
  ``Playlist/list``, ``Request/all(limit:offset:succeeded:failed:waiting:processing:type:)``, ``Users/all``) have untyped
  response schemas in the OpenAPI spec. Their pagination parameters are best-effort until verified against a live server.
- Subsonic-compatible routes (`GET /rest/{method}`) are not wrapped. The API token system is, through
  ``User/apiTokens``, ``User/createApiToken(name:)`` and ``User/deleteApiToken(id:)``.
- Nuxt-internal debug routes and `sample-data` endpoints are out of scope. Safyn targets production Nafyn builds only.
- Last.fm is no longer supported. Scrobbling goes through ListenBrainz, see ``User/listenBrainz``.

## License

Apache License 2.0 — see [LICENSE](LICENSE).
