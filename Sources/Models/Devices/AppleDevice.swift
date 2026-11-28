// Made by Lumaa

import Foundation

/// What an APNs token registered through `User.registerDevice` is used for.
public enum AppleDeviceKind: String, Codable, Sendable, Hashable {
	/// The regular device token, for alert pushes.
	case alert

	/// Push-to-start token for request Live Activities.
	case laStartRequest = "la-start:request"

	/// Push-to-start token for release-countdown Live Activities.
	case laStartRelease = "la-start:release"

	/// Push-to-start token for iOS 27 Now Playing remote sessions.
	case nowPlayingStart = "nowplaying-start"
}

/// The APNs gateway a token belongs to.
public enum APNsEnvironment: String, Codable, Sendable, Hashable {
	/// Xcode builds.
	case sandbox

	/// TestFlight / App Store builds.
	case production
}

/// The push service a registered device's tokens belong to.
public enum DevicePlatform: String, Codable, Sendable, Hashable {
	/// A Nafyn iOS app (APNs).
	case ios

	/// A Nafyn Android app (Firebase Cloud Messaging).
	case android

	/// A platform this version of Safyn doesn't know.
	case unknown

	public init(from decoder: Decoder) throws {
		let raw = try decoder.singleValueContainer().decode(String.self)
		self = DevicePlatform(rawValue: raw) ?? .unknown
	}
}

/// One of the requesting user's registered devices (push tokens), from `User.devices`. Despite the name, it
/// also lists the user's Android devices (``platform`` is `.android`), whose tokens the Nafyn Android app registers.
///
/// The token itself is never returned.
public struct AppleDevice: Codable, Sendable, Hashable, Identifiable {
	/// The device's ID (its login's session ID), as taken by `User.deleteDevice`.
	public let id: String

	/// The push service of the device. Servers older than Android support don't send it: `.ios`.
	public let platform: DevicePlatform

	/// The push features this device registered a token for.
	public let kinds: [AppleDeviceKind]

	/// The APNs gateway the tokens belong to.
	public let environment: APNsEnvironment

	/// A user-assigned device name, if one was given.
	public let deviceName: String?

	/// The alert events this device wants, or `nil` for every event.
	public let events: [String]?

	/// Whether this was registered by the login making the request.
	public let currentSession: Bool

	/// When the device was registered, as a Unix timestamp in milliseconds.
	public let createdAt: Int64

	/// When the device last registered, as a Unix timestamp in milliseconds.
	public let lastSeenAt: Int64

	public init(id: String, platform: DevicePlatform = .ios, kinds: [AppleDeviceKind], environment: APNsEnvironment, deviceName: String?, events: [String]?, currentSession: Bool, createdAt: Int64, lastSeenAt: Int64) {
		self.id = id
		self.platform = platform
		self.kinds = kinds
		self.environment = environment
		self.deviceName = deviceName
		self.events = events
		self.currentSession = currentSession
		self.createdAt = createdAt
		self.lastSeenAt = lastSeenAt
	}

	private enum CodingKeys: String, CodingKey {
		case id, platform, kinds, environment, deviceName, events, currentSession, createdAt, lastSeenAt
	}

	public init(from decoder: Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.id = try container.decode(String.self, forKey: .id)
		self.platform = try container.decodeIfPresent(DevicePlatform.self, forKey: .platform) ?? .ios
		self.kinds = try container.decode([AppleDeviceKind].self, forKey: .kinds)
		self.environment = try container.decode(APNsEnvironment.self, forKey: .environment)
		self.deviceName = try container.decodeIfPresent(String.self, forKey: .deviceName)
		self.events = try container.decodeIfPresent([String].self, forKey: .events)
		self.currentSession = try container.decode(Bool.self, forKey: .currentSession)
		self.createdAt = try container.decode(Int64.self, forKey: .createdAt)
		self.lastSeenAt = try container.decode(Int64.self, forKey: .lastSeenAt)
	}

	/// `createdAt` converted to a `Date`.
	public var createdAtDate: Date {
		Date(timeIntervalSince1970: TimeInterval(createdAt) / 1000)
	}

	/// `lastSeenAt` converted to a `Date`.
	public var lastSeenAtDate: Date {
		Date(timeIntervalSince1970: TimeInterval(lastSeenAt) / 1000)
	}
}

/// What a Live Activity or Now Playing push token registered through `User.registerActivityToken` belongs to.
public enum ActivityKind: String, Codable, Sendable, Hashable {
	/// A download request's Live Activity; `refId` is the request ID.
	case request

	/// A release-countdown Live Activity; `refId` is the release subscription ID.
	case release

	/// A Now Playing remote session; `refId` is the session's `attributes.id`.
	case nowPlaying = "nowplaying"
}
