// Made by Lumaa

import Foundation

/// The `/api/v1/version` path.
public enum Version: NafynEndpoint {

	/// The commit the server was built from, shown at the bottom of Settings. Public — no login needed.
	/// Both fields are empty when the server was built without git. Send this with ``NafynServer/send(_:)``
	/// to get a ``BuildVersion``.
	case current

	public var path: String {
		"/api/v1/version"
	}

	public var methods: [NafynServer.HTTPMethod] {
		[.get]
	}

	public var queries: [URLQueryItem] {
		[]
	}
}
