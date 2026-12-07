// Made by Lumaa

import Foundation

/// One day or period of the changelog (`Changelog.list`).
public struct ChangelogEntry: Codable, Sendable, Hashable, Identifiable {
	/// One change, written for people.
	public struct Change: Codable, Sendable, Hashable {
		/// The part of Nafyn it is about.
		public let platform: ChangelogPlatform
		public let text: String

		public init(platform: ChangelogPlatform, text: String) {
			self.platform = platform
			self.text = text
		}
	}

	/// First day, `YYYY-MM-DD`.
	public let start: String

	/// Last day, `YYYY-MM-DD` (the same as ``start`` for one day).
	public let end: String

	/// The day or period as people read it, e.g. "December 4-7". English.
	public let label: String

	public let changes: [Change]

	public var id: String { start }

	public init(start: String, end: String, label: String, changes: [Change]) {
		self.start = start
		self.end = end
		self.label = label
		self.changes = changes
	}
}

/// Which part of Nafyn a ``ChangelogEntry/Change`` is about.
public enum ChangelogPlatform: String, Codable, Sendable, Hashable {
	/// The server and the web app.
	case nafyn
	case ios
	case android
}
