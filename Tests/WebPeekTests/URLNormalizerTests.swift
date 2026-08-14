import XCTest
@testable import WebPeek

final class URLNormalizerTests: XCTestCase {
    func testAddsHTTPSToBareDomain() {
        XCTAssertEqual(URLNormalizer.normalize("example.com")?.absoluteString, "https://example.com")
    }

    func testPreservesPathAndQuery() {
        XCTAssertEqual(
            URLNormalizer.normalize("https://example.com/docs?q=swift")?.absoluteString,
            "https://example.com/docs?q=swift"
        )
    }

    func testAcceptsLocalHosts() {
        XCTAssertEqual(URLNormalizer.normalize("localhost:8080")?.absoluteString, "https://localhost:8080")
        XCTAssertEqual(URLNormalizer.normalize("http://10.0.0.2")?.absoluteString, "http://10.0.0.2")
    }

    func testRejectsUnsupportedOrMalformedInput() {
        XCTAssertNil(URLNormalizer.normalize("ftp://example.com"))
        XCTAssertNil(URLNormalizer.normalize("not a url"))
        XCTAssertNil(URLNormalizer.normalize(""))
    }

    func testUsesModernMacDesktopUserAgent() {
        XCTAssertTrue(DesktopUserAgent.chromeMac.contains("Macintosh"))
        XCTAssertTrue(DesktopUserAgent.chromeMac.contains("Chrome/136.0.0.0"))
        XCTAssertTrue(DesktopUserAgent.chromeMac.contains("Safari/537.36"))
    }
}
