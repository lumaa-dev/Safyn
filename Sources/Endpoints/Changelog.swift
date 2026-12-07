// Made by Lumaa

import Foundation

/// The `/api/v1/changelog` path.
public enum Changelog: NafynEndpoint {

	/// What changed in Nafyn, newest first, for Settings: one entry per day, or per period of days that saw only a
	/// few changes ("December 4-7", never across two months). English only, written for people.
	///
	/// Returns `[`` ChangelogEntry``]`.
	case list

	public var path: String {
		"/api/v1/changelog"
	}

	public var methods: [NafynServer.HTTPMethod] {
		[.get]
	}

	public var queries: [URLQueryItem] {
		[]
	}
}
