import AppKit

/// Bridge between background work and the UI.
public final class UI {
    public static let shared = UI()
    public var onRefresh: (() -> Void)?
    public var onOpenSettings: (() -> Void)?

    public func refresh() {
        // Background rename workers call this constantly; AppKit must only
        // be touched from the main thread or we deadlock the text views.
        if Thread.isMainThread { onRefresh?() }
        else { DispatchQueue.main.async { [weak self] in self?.onRefresh?() } }
    }

    public func notify(_ msg: String) {
        let deliver = {
            let n = NSUserNotification()
            n.title = "AI FileRenamer"
            n.informativeText = msg
            NSUserNotificationCenter.default.deliver(n)
        }
        if Thread.isMainThread { deliver() }
        else { DispatchQueue.main.async(execute: deliver) }
    }
}
