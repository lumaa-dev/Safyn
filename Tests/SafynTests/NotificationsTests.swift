// Made by Lumaa

import Testing
import Foundation
@testable import Safyn

@Suite("Notifications Endpoints")
struct NotificationsTests {

	@Test("Listing notifications, all and unread")
	func list() async throws {
		let server = try await authenticatedServer()
		let all: InboxNotificationPage = try await server.send(Notifications.list(limit: 5))
		#expect(all.items.count <= 5)
		let unread: InboxNotificationPage = try await server.send(Notifications.list(filter: .unread))
		#expect(unread.items.allSatisfy { !$0.read })
		#expect(unread.total == all.unread)
	}

	@Test("Unread count and marking everything read")
	func markAll() async throws {
		let server = try await authenticatedServer()
		let _: UnreadNotificationCount = try await server.send(Notifications.unreadCount)
		let marked: MarkNotificationsResponse = try await server.send(Notifications.markAll(upTo: Date()))
		#expect(marked.unread >= 0)
	}

	@Test("Marking nothing is refused")
	func markNothing() async throws {
		let server = try await authenticatedServer()
		await #expect(throws: NafynError.self) {
			let _: MarkNotificationsResponse = try await server.send(Notifications.mark(ids: []))
		}
	}

	@Test("Sending without a recipient is refused")
	func sendNobody() async throws {
		let server = try await authenticatedServer()
		await #expect(throws: NafynError.self) {
			let _: SentNotificationResponse = try await server.send(Notifications.send(recipients: [], title: "Hi", body: "Hello"))
		}
	}
}
