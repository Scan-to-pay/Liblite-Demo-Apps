import XCTest
@testable import MasterPassKitDemo

final class SDKBundleTests: XCTestCase {
    func testDistributionIncludesExpectedFrameworkAndCertificates() {
        let framework = SDKBundleDiagnostics.framework
        XCTAssertEqual(framework.bundleURL.lastPathComponent, "MasterPassKit.framework")
        XCTAssertEqual(framework.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String, "1.44")
        // The vendor's build 149 ZIP reports CFBundleVersion 125 in both slices.
        XCTAssertEqual(framework.object(forInfoDictionaryKey: "CFBundleVersion") as? String, "125")
        XCTAssertEqual(SDKBundleDiagnostics.certificateNames, ["AmazonRootCA1", "GoDaddyRootCAG2", "GoDaddyR1", "leaf_cert"])
        XCTAssertEqual(SDKBundleDiagnostics.unreadableCertificates(in: framework), [])
    }

    func testMissingCertificatesAreReported() {
        XCTAssertEqual(SDKBundleDiagnostics.unreadableCertificates(in: Bundle(for: Self.self)),
                       SDKBundleDiagnostics.certificateNames)
    }
}
