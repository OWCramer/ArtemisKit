// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0.
// If a copy of the MPL was not distributed with this file, You can obtain one at
// https://mozilla.org/MPL/2.0/.

import Foundation
import Testing
@testable import ArtemisKit

@MainActor
@Test func gamesOpenOnlyWebLinks() {
    #expect(ArtemisPlayer.webURL("https://example.com/news") != nil)
    #expect(ArtemisPlayer.webURL("HTTP://example.com") != nil)
    #expect(ArtemisPlayer.webURL("file:///etc/passwd") == nil)
    #expect(ArtemisPlayer.webURL("tel:123") == nil)
    #expect(ArtemisPlayer.webURL("shiori://settings") == nil)
    #expect(ArtemisPlayer.webURL("https:") == nil)
    #expect(ArtemisPlayer.webURL("C:\\game\\manual.html") == nil)
}
