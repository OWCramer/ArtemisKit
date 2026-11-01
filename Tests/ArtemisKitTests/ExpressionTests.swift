// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0.
// If a copy of the MPL was not distributed with this file, You can obtain one at
// https://mozilla.org/MPL/2.0/.

import Testing
@testable import ArtemisKit

@Suite struct ExpressionTests {
    private func eval(_ source: String, _ variables: [String: String] = [:]) throws -> String {
        try ArtemisExpression.evaluate(source) { variables[$0] }.text
    }

    @Test func addsNumbersAndJoinsStrings() throws {
        #expect(try eval("1 + 2") == "3")
        #expect(try eval("foo + bar", ["foo": "1", "bar": "2"]) == "3")
        #expect(try eval("foo + 'bar'", ["foo": "1"]) == "1bar")
    }

    @Test func variablesJoinAsWritten() throws {
        // Button macros build child ids this way: 100.10 must not collapse to 100.1.
        #expect(try eval("id + '.1'", ["id": "100.10"]) == "100.10.1")
        #expect(try eval("id + 1", ["id": "100.10"]) == "101.1")
    }

    @Test func wholeNumbersDivideAsIntegers() throws {
        #expect(try eval("(i - 1) / 4", ["i": "7"]) == "1")
    }

    @Test func refusesDeepNesting() throws {
        #expect(try eval(String(repeating: "(", count: 20) + "1" + String(repeating: ")", count: 20)) == "1")
        #expect(throws: ExpressionError.self) {
            try eval(String(repeating: "(", count: 100_000) + "1" + String(repeating: ")", count: 100_000))
        }
        #expect(throws: ExpressionError.self) { try eval(String(repeating: "!", count: 100_000) + "1") }
    }

    @Test func saturatingConversionNeverTraps() {
        #expect(Int(saturating: 3.9) == 3)
        #expect(Int(saturating: -3.9) == -3)
        #expect(Int(saturating: .nan) == 0)
        #expect(Int(saturating: .infinity) == .max)
        #expect(Int(saturating: -.infinity) == .min)
        #expect(Int(saturating: 1e300) == .max)
    }

}
