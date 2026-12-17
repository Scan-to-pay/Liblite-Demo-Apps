import Foundation
import MasterPassKit
import Security

enum SDKBundleDiagnostics {
    static let package = "MasterPassKit 1.44 build 149"
    static let framework = Bundle(for: MPMasterPass.self)
    static let certificateNames = ["AmazonRootCA1", "GoDaddyRootCAG2", "GoDaddyR1", "leaf_cert"]

    // Inspect packaging only. The SDK performs its own trust evaluation during checkout.
    static func unreadableCertificates(in bundle: Bundle) -> [String] {
        certificateNames.filter { name in
            guard let url = bundle.url(forResource: name, withExtension: "cer"),
                  let data = try? Data(contentsOf: url) else { return true }
            return SecCertificateCreateWithData(nil, data as CFData) == nil
        }
    }
}

final class DiagnosticLogger {
    private let lock = NSLock()
    private var entries: [String] = []
    private let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS ZZZZZ"
        return formatter
    }()

    var onChange: ((String) -> Void)?

    func append(_ message: String) {
        lock.lock()
        let timestamp = formatter.string(from: Date())
        let thread = Thread.isMainThread ? "main" : "background"
        let entry = "[\(timestamp)] [\(thread)] \(message)"
        entries.append(entry)
        let snapshot = entries.joined(separator: "\n")
        lock.unlock()

        print("[MasterPassKitDemo] \(entry)")
        DispatchQueue.main.async { [weak self] in
            self?.onChange?(snapshot)
        }
    }

    func clear() {
        lock.lock()
        entries.removeAll()
        lock.unlock()
        DispatchQueue.main.async { [weak self] in
            self?.onChange?("")
        }
    }

    func snapshot() -> String {
        lock.lock()
        defer { lock.unlock() }
        return entries.joined(separator: "\n")
    }
}

final class CheckoutInvocationWatchdog {
    private let lock = NSLock()
    private var activeRun: UUID?

    func start(logger: DiagnosticLogger) -> UUID {
        let run = UUID()
        lock.lock()
        activeRun = run
        lock.unlock()

        for delay in [5, 15, 30, 60] {
            DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + .seconds(delay)) { [weak self] in
                guard self?.isActive(run) == true else { return }
                logger.append("WATCHDOG: checkout() has not returned after \(delay) seconds.")
            }
        }
        return run
    }

    func stop(_ run: UUID) {
        lock.lock()
        if activeRun == run {
            activeRun = nil
        }
        lock.unlock()
    }

    private func isActive(_ run: UUID) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return activeRun == run
    }
}
