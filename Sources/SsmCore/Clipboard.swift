import Foundation

/// The pasteboard as the copier sees it, so the clear rules run against a fake with no AppKit.
public protocol ClipboardSink: AnyObject {
    var changeCount: Int { get }
    /// Replaces the clipboard with one plain-text item that also carries each marker type, and returns the new change count.
    func replace(with value: String, markers: [String]) -> Int
    func clear()
}

/// Copies a secret the way a password manager does: marked so clipboard managers skip it, then cleared
/// after a delay if nothing has been copied since. The value is never held past the copy, only a change count.
public final class SecretCopier {
    /// The nspasteboard.org markers, the same ones 1Password and Maccy honour.
    public static let concealedType = "org.nspasteboard.ConcealedType"
    public static let transientType = "org.nspasteboard.TransientType"
    public static let clearAfter: TimeInterval = 60
    public static var notice: String { "Copied, clears in \(Int(clearAfter))s" }

    private let sink: ClipboardSink
    private let schedule: (TimeInterval, @escaping () -> Void) -> Void

    public init(
        sink: ClipboardSink,
        schedule: @escaping (TimeInterval, @escaping () -> Void) -> Void = { delay, work in
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
        }
    ) {
        self.sink = sink
        self.schedule = schedule
    }

    public func copy(_ value: String) {
        let stamp = sink.replace(with: value, markers: [Self.concealedType, Self.transientType])
        // A later copy, from here or anywhere, moves the change count, so an old timer never wipes newer content.
        schedule(Self.clearAfter) { [sink] in
            if sink.changeCount == stamp { sink.clear() }
        }
    }
}

/// An in-memory clipboard for the checks and the headless driver, which must never touch the real one.
public final class MemoryClipboard: ClipboardSink {
    public private(set) var changeCount = 0
    public private(set) var text: String?
    public private(set) var types: [String] = []

    public init() {}

    public func replace(with value: String, markers: [String]) -> Int {
        text = value
        types = ["public.utf8-plain-text"] + markers
        changeCount += 1
        return changeCount
    }

    public func clear() {
        text = nil
        types = []
        changeCount += 1
    }
}
