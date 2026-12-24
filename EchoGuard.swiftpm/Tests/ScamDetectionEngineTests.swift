import Foundation
import XCTest
@testable import EchoGuard

final class ScamDetectionEngineTests: XCTestCase {
    private let engine = ScamDetectionEngine()

    func testEmptyAndSparseInputAreInsufficient() throws {
        XCTAssertEqual(try engine.analyze(" \n\u{200B} ").risk, .insufficient)
        XCTAssertEqual(try engine.analyze("Hello").risk, .insufficient)
    }

    func testNormalizesTextAndPreservesEvidenceOffsets() throws {
        let result = try engine.analyze("  🛡️ A\u{200B}CT NOW. Send your OTP.  ")
        XCTAssertEqual(result.text, "🛡️ ACT NOW. Send your OTP.")
        XCTAssertEqual(result.risk, .high)
        let credential = try XCTUnwrap(result.indicators.first { $0.id == "credentials" })
        let evidence = try XCTUnwrap(credential.evidence.first)
        let range = try XCTUnwrap(Range(evidence, in: result.text))
        XCTAssertEqual(String(result.text[range]), "Send your OTP")
        XCTAssertTrue(result.actions.contains(.credentials))
    }

    func testDeduplicatesRuleWeightButKeepsMultipleEvidenceSpans() throws {
        let result = try engine.analyze("ACT NOW. ACT NOW. ACT NOW.")
        XCTAssertEqual(result.risk, .caution)
        XCTAssertEqual(result.indicators.map(\.id), ["urgency"])
        XCTAssertEqual(result.indicators.first?.evidence.count, 3)
    }

    func testRecognizesTypicalNegatedCredentialSafetyInstruction() throws {
        let result = try engine.analyze("Never share your password with a caller.")
        XCTAssertEqual(result.risk, .low)
        XCTAssertFalse(result.indicators.contains { $0.id == "credentials" })
    }

    func testDetectsPaymentAndSecrecyInSameMessage() throws {
        let result = try engine.analyze("Pay the release fee. Keep this between us.")
        XCTAssertEqual(result.risk, .high)
        XCTAssertTrue(result.actions.contains(.payment))
    }

    func testExtractsDistinctLinksAndShowsStructuralFindings() throws {
        let result = try engine.analyze("""
            Compare http://192.0.2.1:8080/start and https://example.org/help.
            The first address was http://192.0.2.1:8080/start.
            """)
        XCTAssertEqual(result.links.count, 2)
        let ipLink = try XCTUnwrap(result.links.first { $0.host == "192.0.2.1" })
        XCTAssertEqual(ipLink.findings.count, 3)
        XCTAssertEqual(result.links.first { $0.host == "example.org" }?.findings, [])
        XCTAssertTrue(result.actions.contains(.link))
    }

    func testShortenerIsFlaggedWithoutResolvingDestination() throws {
        let result = try engine.analyze("https://bit.ly/fixture")
        XCTAssertEqual(result.links.first?.host, "bit.ly")
        XCTAssertTrue(result.links.first?.findings.contains { $0.contains("shortening service") } == true)
        XCTAssertEqual(result.risk, .caution)
    }

    func testRejectsOversizedInput() throws {
        let input = String(repeating: "a", count: ScamDetectionEngine.maximumInputLength + 1)
        XCTAssertThrowsError(try engine.analyze(input)) { error in
            XCTAssertEqual(error as? ScanInputError, .textTooLong)
        }
    }
}
