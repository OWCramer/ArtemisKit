// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0.
// If a copy of the MPL was not distributed with this file, You can obtain one at
// https://mozilla.org/MPL/2.0/.

import Foundation
import Testing
@testable import ArtemisKit

private let root = URL(fileURLWithPath: "/tmp/game/saves", isDirectory: true)

@Test func savePathsStayInTheSaveFolder() {
    #expect(containedSavePath("save01.dat", in: root)?.path == "/tmp/game/saves/save01.dat")
    #expect(containedSavePath("sub/../thumb.png", in: root)?.path == "/tmp/game/saves/thumb.png")
    // Games build absolute paths from s.savepath.
    #expect(containedSavePath("/tmp/game/saves/save01.dat", in: root)?.path == "/tmp/game/saves/save01.dat")
    #expect(containedSavePath("/tmp/game/saves/./x/../y.dat", in: root)?.path == "/tmp/game/saves/y.dat")
}

@Test func savePathsCannotLeaveTheSaveFolder() {
    #expect(containedSavePath("../global.json", in: root) == nil)
    #expect(containedSavePath("sub/../../other/save.dat", in: root) == nil)
    #expect(containedSavePath("/tmp/game/other.dat", in: root) == nil)
    #expect(containedSavePath("/etc/passwd", in: root) == nil)
    // A sibling whose name starts with the folder's.
    #expect(containedSavePath("/tmp/game/saves2/x.dat", in: root) == nil)
    #expect(containedSavePath("../saves2/x.dat", in: root) == nil)
    // A root given with a trailing slash behaves the same.
    let slashed = URL(fileURLWithPath: "/tmp/game/saves/")
    #expect(containedSavePath("../saves2/x.dat", in: slashed) == nil)
    #expect(containedSavePath("x.dat", in: slashed)?.path == "/tmp/game/saves/x.dat")
}
