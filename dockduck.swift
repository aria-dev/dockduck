// dockduck: hide the Dock only while a window reaches into its area.
// Assumes the Dock is at the bottom of the screen.
import AppKit

typealias GetFn = @convention(c) () -> Bool
typealias SetFn = @convention(c) (Bool) -> Void

// Private CoreDock calls: instant, no Dock restart, no permission prompt.
let handle = dlopen("/System/Library/Frameworks/ApplicationServices.framework/ApplicationServices", RTLD_NOW)
guard let g = dlsym(handle, "CoreDockGetAutoHideEnabled"),
      let s = dlsym(handle, "CoreDockSetAutoHideEnabled") else {
    fputs("dockduck: CoreDock API not available on this macOS\n", stderr)
    exit(1)
}
let isAutoHidden = unsafeBitCast(g, to: GetFn.self)
let setAutoHide = unsafeBitCast(s, to: SetFn.self)

let tolerance: CGFloat = 8      // a maximised window ending at the Dock's top counts
let debug = CommandLine.arguments.contains("--debug")
var dockHeight: CGFloat = 70    // replaced by the measured value once the Dock shows
var dockScreenID: NSNumber?

@Sendable func screenID(_ s: NSScreen) -> NSNumber? {
    s.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
}

func check() {
    // Find the display holding the Dock, and its height.
    for s in NSScreen.screens {
        let inset = s.visibleFrame.minY - s.frame.minY
        if inset > 30 { dockHeight = inset; dockScreenID = screenID(s) }
    }
    guard let primary = NSScreen.screens.first else { return }
    let screen = NSScreen.screens.first { screenID($0) == dockScreenID } ?? primary

    // CGWindow coordinates start at the top-left of the primary display.
    let f = screen.frame
    let area = CGRect(x: f.minX, y: primary.frame.height - f.maxY, width: f.width, height: f.height)
    let limit = area.maxY - dockHeight - tolerance

    let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                          kCGNullWindowID) as? [[String: Any]] ?? []
    let blockers = list.filter { w in
        guard w[kCGWindowLayer as String] as? Int == 0,
              (w[kCGWindowAlpha as String] as? Double ?? 0) > 0.05,
              let dict = w[kCGWindowBounds as String] as? NSDictionary,
              let r = CGRect(dictionaryRepresentation: dict),
              r.width > 100, r.height > 100 else { return false }
        let onScreen = r.intersection(area)
        return !onScreen.isNull && onScreen.width > 100 && onScreen.maxY >= limit
    }

    let hide = !blockers.isEmpty
    if debug {
        let names = blockers.compactMap { $0[kCGWindowOwnerName as String] as? String }
        print("dockHeight=\(dockHeight) autohide=\(isAutoHidden()) wanted=\(hide) blockers=\(names)")
    }
    if hide != isAutoHidden() { setAutoHide(hide) }
}

setvbuf(stdout, nil, _IOLBF, 0)
let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in check() }
app.run()
