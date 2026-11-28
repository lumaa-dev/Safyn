// Made by Lumaa

import Foundation

/// The commit a Nafyn server was built from, from `Version.current`.
public struct BuildVersion: Codable, Sendable, Hashable {
	/// The full commit hash, or an empty string when the server was built without git.
	public let commit: String

	/// The first 7 characters of ``commit``.
	public let shortCommit: String

	public init(commit: String, shortCommit: String) {
		self.commit = commit
		self.shortCommit = shortCommit
	}
}
