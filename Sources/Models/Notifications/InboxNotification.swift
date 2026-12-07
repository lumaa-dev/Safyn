// Made by Lumaa

import Foundation

/// One notification of the requesting user (`Notifications.list`): a push they were sent, or a hand-written one.
public struct InboxNotification: Codable, Sendable, Hashable, Identifiable {
	/// Where opening a notification leads.
	public struct Link: Codable, Sendable, Hashable {
		/// `album`, `track` or `requests`.
		public let type: LinkType

		/// The album's release-group / the track's recording MusicBrainz ID; `nil` for `requests`.
		public let id: String?

		public init(type: LinkType, id: String? = nil) {
			self.type = type
			self.id = id
		}
	}

	public enum LinkType: String, Codable, Sendable, Hashable {
		case album
		case track
		case requests
	}

	/// Who wrote a hand-written notification.
	public struct Sender: Codable, Sendable, Hashable {
		public let id: String
		public let username: String
		public let displayName: String?

		public init(id: String, username: String, displayName: String? = nil) {
			self.id = id
			self.username = username
			self.displayName = displayName
		}
	}

	public let id: String

	/// `request.created`, `request.accepted`, `request.denied`, `request.completed`, `request.failed`,
	/// `release.out` or `custom` (hand-written).
	public let kind: String

	/// English text; for `custom`, exactly as written.
	public let title: String
	public let body: String

	/// The localization keys the app ships for this push (`NAFYN_*_TITLE` / `_BODY`); `nil` for `custom`.
	public let titleKey: String?
	public let bodyKey: String?

	/// Arguments of the localized strings, in order.
	public let args: [String]

	/// A cover or artist picture, secondary to the text.
	public let imageUrl: String?

	/// Where opening it leads, when anywhere (never for `custom`).
	public let link: Link?

	/// Who wrote a `custom` notification (`nil` once that account is deleted).
	public let sender: Sender?

	/// Unix timestamp (milliseconds).
	public let createdAt: Int64

	public let read: Bool

	/// Unix timestamp (milliseconds) of when it was read.
	public let readAt: Int64?

	/// Whether it is a hand-written notification.
	public var isCustom: Bool { kind == "custom" }

	/// ``createdAt`` as a `Date`.
	public var createdDate: Date { Date(timeIntervalSince1970: TimeInterval(createdAt) / 1000) }

	public init(id: String, kind: String, title: String, body: String, titleKey: String? = nil, bodyKey: String? = nil, args: [String] = [], imageUrl: String? = nil, link: Link? = nil, sender: Sender? = nil, createdAt: Int64, read: Bool, readAt: Int64? = nil) {
		self.id = id
		self.kind = kind
		self.title = title
		self.body = body
		self.titleKey = titleKey
		self.bodyKey = bodyKey
		self.args = args
		self.imageUrl = imageUrl
		self.link = link
		self.sender = sender
		self.createdAt = createdAt
		self.read = read
		self.readAt = readAt
	}
}

/// A page of `Notifications.list`, with the user's whole unread count.
public struct InboxNotificationPage: Codable, Sendable, Hashable {
	public let items: [InboxNotification]
	public let page: Int
	public let limit: Int
	public let total: Int
	public let hasMore: Bool

	/// Unread notifications of the user, whatever the filter: the app icon badge.
	public let unread: Int

	public init(items: [InboxNotification], page: Int, limit: Int, total: Int, hasMore: Bool, unread: Int) {
		self.items = items
		self.page = page
		self.limit = limit
		self.total = total
		self.hasMore = hasMore
		self.unread = unread
	}
}

/// The result of `Notifications.unreadCount`.
public struct UnreadNotificationCount: Codable, Sendable, Hashable {
	public let unread: Int

	public init(unread: Int) {
		self.unread = unread
	}
}

/// The result of `Notifications.mark` / `Notifications.markAll`.
public struct MarkNotificationsResponse: Codable, Sendable, Hashable {
	/// How many notifications changed.
	public let changed: Int

	/// The user's unread count afterwards.
	public let unread: Int

	public init(changed: Int, unread: Int) {
		self.changed = changed
		self.unread = unread
	}
}

/// The result of `Notifications.send`.
public struct SentNotificationResponse: Codable, Sendable, Hashable {
	/// How many accounts received it.
	public let sent: Int

	public init(sent: Int) {
		self.sent = sent
	}
}

/// An account a hand-written notification can be sent to (`Notifications.recipients`).
public struct NotificationRecipient: Codable, Sendable, Hashable, Identifiable {
	public let id: String
	public let username: String
	public let displayName: String?

	/// Avatar version token; the picture is `User.avatar(id:)`.
	public let avatar: String?

	public init(id: String, username: String, displayName: String? = nil, avatar: String? = nil) {
		self.id = id
		self.username = username
		self.displayName = displayName
		self.avatar = avatar
	}
}
