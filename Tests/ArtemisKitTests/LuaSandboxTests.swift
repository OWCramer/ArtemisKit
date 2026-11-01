// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0.
// If a copy of the MPL was not distributed with this file, You can obtain one at
// https://mozilla.org/MPL/2.0/.

import CLua
import Foundation
import Testing

/// A host whose only file is `mod/util.lua`; everything else answers nothing.
private func makeHost() -> UnsafeMutablePointer<ArtemisLuaHost> {
    let host = UnsafeMutablePointer<ArtemisLuaHost>.allocate(capacity: 1)
    host.initialize(to: ArtemisLuaHost())
    host.pointee.tag = { _, _, _, _, _ in }
    host.pointee.var = { _, _ in nil }
    host.pointee.debug = { _, _ in }
    host.pointee.read_file = { _, path, length in
        guard let path, String(cString: path) == "mod/util.lua" else { return nil }
        let source = Array("return { answer = 42 }".utf8)
        let buffer = malloc(source.count)!.assumingMemoryBound(to: CChar.self)
        source.withUnsafeBytes { buffer.update(from: $0.bindMemory(to: CChar.self).baseAddress!, count: source.count) }
        length?.pointee = source.count
        return buffer
    }
    host.pointee.script_stack = { _ in nil }
    host.pointee.unsupported = { _, _ in }
    host.pointee.mouse_point = { _, _, _ in }
    host.pointee.set_event_handler = { _, _, _ in }
    host.pointee.query = { _, _, _, _, _ in nil }
    return host
}

/// Runs `code` in a fresh state: nil on success, or the Lua error.
private func run(_ code: [UInt8]) -> String? {
    let host = makeHost()
    let lua = artemis_lua_open(host)
    defer {
        artemis_lua_close(lua)
        host.deinitialize(count: 1)
        host.deallocate()
    }
    let error = code.withUnsafeBytes { artemis_lua_run(lua, $0.bindMemory(to: CChar.self).baseAddress, code.count, "test") }
    guard let error else { return nil }
    defer { free(error) }
    return String(cString: error)
}

private func run(_ code: String) -> String? { run(Array(code.utf8)) }

@Test func luaSandboxRemovesHostAccess() {
    #expect(run("""
        assert(package == nil and debug == nil and module == nil)
        assert(dofile == nil and loadfile == nil)
        assert(os.remove == nil and os.rename == nil and os.getenv == nil)
        assert(os.exit == nil and os.tmpname == nil and os.setlocale == nil)
        assert(io.popen == nil and io.write == nil and io.output == nil and io.input == nil)
        """) == nil)
}

@Test func luaSandboxKeepsWhatGamesUse() {
    #expect(run("""
        assert(type(os.time()) == 'number' and type(os.clock()) == 'number')
        assert(type(os.date('%Y')) == 'string' and os.difftime(2, 1) == 1)
        assert(os.execute('start x') == -1)
        assert(math.floor(1.5) == 1 and string.gfind and table.insert and coroutine.create)
        assert(io.open('missing.txt') == nil)
        assert(type(io.close) == 'function' and type(io.lines) == 'function')
        assert(require('mod.util').answer == 42)
        assert(not pcall(require, 'missing'))
        """) == nil)
}

@Test func luaRefusesPrecompiledChunks() {
    // Through Lua's own loaders.
    #expect(run("""
        local dumped = string.dump(function() return 1 end)
        local f, message = loadstring(dumped)
        assert(f == nil and message:find('precompiled'))
        local served = false
        f = load(function() if served then return nil end served = true return dumped end)
        assert(f == nil)
        """) == nil)
    // Straight into the bridge.
    let error = run(Array("\u{1B}Lua\u{51}\u{00}".utf8))
    #expect(error?.contains("precompiled") == true)
}

@Test func luaVarargCallWithManyParametersDoesNotOverflow() {
    // CVE-2014-5461: a vararg function with many fixed parameters, called with few arguments.
    let parameters = (1 ... 180).map { "a\($0)" }.joined(separator: ", ")
    #expect(run("local function f(\(parameters), ...) return a1 end for i = 1, 100 do f() end") == nil)
}
