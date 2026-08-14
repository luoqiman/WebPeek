import AppKit

@MainActor
final class WindowDragController {
    private weak var window: NSWindow?
    private var monitor: Any?
    private var dragStartLocation: NSPoint?
    private var frameAtDragStart: NSRect?
    private var didMoveWindow = false

    func attach(to window: NSWindow) {
        stop()
        self.window = window

        let mask = NSEvent.EventTypeMask.leftMouseDown
            .union(.leftMouseDragged)
            .union(.leftMouseUp)
        monitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            self?.handle(event) ?? event
        }
    }

    func stop() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
        dragStartLocation = nil
        frameAtDragStart = nil
        window = nil
    }

    private func handle(_ event: NSEvent) -> NSEvent {
        guard let window, event.window === window else { return event }

        switch event.type {
        case .leftMouseDown:
            dragStartLocation = NSEvent.mouseLocation
            frameAtDragStart = window.frame
            didMoveWindow = false
        case .leftMouseDragged:
            guard let dragStartLocation, let frameAtDragStart else { return event }
            let currentLocation = NSEvent.mouseLocation
            let deltaX = currentLocation.x - dragStartLocation.x
            let deltaY = currentLocation.y - dragStartLocation.y

            if !didMoveWindow && hypot(deltaX, deltaY) >= 4 {
                didMoveWindow = true
            }
            if didMoveWindow {
                window.setFrameOrigin(NSPoint(
                    x: frameAtDragStart.origin.x + deltaX,
                    y: frameAtDragStart.origin.y + deltaY
                ))
            }
        case .leftMouseUp:
            dragStartLocation = nil
            frameAtDragStart = nil
            didMoveWindow = false
        default:
            break
        }

        return event
    }
}
