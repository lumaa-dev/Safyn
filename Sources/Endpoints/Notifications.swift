// Made by Lumaa

import Foundation

/// API endpoints under the `/api/v1/notifications` path — the requesting user's notifications (every push they
/// were sent, plus hand-written ones), their read state, and sending hand-written notifications.
public enum Notifications: NafynEndpoint {

	/// The requesting user's notifications, newest first, paginated. Listing never marks anything read.
	///
	/// Returns ``InboxNotificationPage`` (its `unread` is the whole unread count, the app icon badge).
	/// - Parameters:
	///   - filter: `.unread` lists unread notifications only.
	///   - page: 1-indexed page number. Defaults to `1` server-side.
	///   - limit: Items per page. Defaults to `50` server-side, capped at `200`.
	case list(filter: NotificationFilter = .all, page: Int? = nil, limit: Int? = nil)

	/// How many of the requesting user's notifications are unread.
	///
	/// Returns ``UnreadNotificationCount``.
	case unreadCount

	/// Marks some notifications read (or unread, with `read: false`). Every device of the user then gets the
	/// new app icon badge.
	///
	/// Returns ``MarkNotificationsResponse``.
	/// - Parameters:
	///   - ids: The notifications to mark (at most 500).
	///   - read: `false` marks them unread.
	case mark(ids: [String], read: Bool = true)

	/// Marks every notification read (or unread), only those created at or before `upTo` when given - what the
	/// screen showed when it was opened, so one arriving meanwhile stays unread.
	///
	/// Returns ``MarkNotificationsResponse``.
	case markAll(upTo: Date? = nil, read: Bool = true)

	/// Sends a hand-written notification (a title and a body, nothing attached, leading nowhere) to one or more
	/// accounts. Requires ``Permissions/createNotifications``.
	///
	/// Returns ``SentNotificationResponse``. A 400 means a missing or too long title (80) / body (500), no
	/// recipient, or an unknown one; a 403, no permission.
	case send(recipients: [String], title: String, body: String)

	/// Every account a hand-written notification can be sent to. Requires ``Permissions/createNotifications``.
	///
	/// Returns `[`` NotificationRecipient``]`.
	case recipients

	public var path: String {
		switch self {
			case .list, .send:
				return "/api/v1/notifications"
			case .unreadCount:
				return "/api/v1/notifications/unread"
			case .mark, .markAll:
				return "/api/v1/notifications/read"
			case .recipients:
				return "/api/v1/notifications/recipients"
		}
	}

	public var methods: [NafynServer.HTTPMethod] {
		switch self {
			case .list, .unreadCount, .recipients:
				return [.get]
			case .mark, .markAll, .send:
				return [.post]
		}
	}

	public var queries: [URLQueryItem] {
		switch self {
			case .list(let filter, let page, let limit):
				var items = [URLQueryItem(name: "filter", value: filter.rawValue)]
				if let page { items.append(URLQueryItem(name: "page", value: String(page))) }
				if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
				return items
			default:
				return []
		}
	}

	public var body: AnyEncodable? {
		switch self {
			case .mark(let ids, let read):
				return AnyEncodable(MarkNotificationsRequest(ids: ids, all: nil, upTo: nil, read: read))
			case .markAll(let upTo, let read):
				return AnyEncodable(MarkNotificationsRequest(ids: nil, all: true, upTo: upTo.map { Int64(($0.timeIntervalSince1970 * 1000).rounded()) }, read: read))
			case .send(let recipients, let title, let body):
				return AnyEncodable(SendNotificationRequest(recipients: recipients, title: title, body: body))
			default:
				return nil
		}
	}
}

/// Which notifications `Notifications.list` returns.
public enum NotificationFilter: String, Codable, Sendable, Hashable {
	case all
	case unread
}

struct MarkNotificationsRequest: Encodable, Sendable {
	let ids: [String]?
	let all: Bool?
	let upTo: Int64?
	let read: Bool
}

struct SendNotificationRequest: Encodable, Sendable {
	let recipients: [String]
	let title: String
	let body: String
}
