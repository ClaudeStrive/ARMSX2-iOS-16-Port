// Multi-touch-safe replacement for DragGesture(minimumDistance: 0) on iOS 16/17.
//
// On iOS 16, holding a SwiftUI drag on one virtual-pad control (an analog stick)
// stopped other on-screen controls from responding. Below iOS 18 these controls
// therefore track their finger with a plain UIKit view, which gets its own touch
// independently of every other control. iOS 18+ keeps the original SwiftUI
// gesture. Needs proper testing on device.
import SwiftUI
import UIKit

/// The subset of DragGesture.Value the virtual pad uses, in the view's local space.
struct TouchDragValueCompat {
    var startLocation: CGPoint
    var location: CGPoint
    var time: Date

    var translation: CGSize {
        CGSize(width: location.x - startLocation.x, height: location.y - startLocation.y)
    }

    init(startLocation: CGPoint, location: CGPoint, time: Date) {
        self.startLocation = startLocation
        self.location = location
        self.time = time
    }

    init(_ value: DragGesture.Value) {
        self.init(startLocation: value.startLocation, location: value.location, time: value.time)
    }
}

enum TouchDragCompatPolicy {
    static var usesUIKitTracking: Bool {
        ProcessInfo.processInfo.operatingSystemVersion.majorVersion < 18
    }
}

extension View {
    /// `simultaneous` picks `.simultaneousGesture` over `.gesture` on iOS 18+.
    /// `circular` limits the UIKit touch area to the inscribed circle, like
    /// `.contentShape(Circle())`.
    @ViewBuilder
    func touchDragCompat(
        simultaneous: Bool = false,
        circular: Bool = false,
        onChanged: @escaping @MainActor (TouchDragValueCompat) -> Void,
        onEnded: @escaping @MainActor (TouchDragValueCompat) -> Void
    ) -> some View {
        if TouchDragCompatPolicy.usesUIKitTracking {
            overlay(
                TouchTrackingSurface(circular: circular, onChanged: onChanged, onEnded: onEnded)
            )
        } else {
            let gesture = DragGesture(minimumDistance: 0, coordinateSpace: .local)
                .onChanged { onChanged(TouchDragValueCompat($0)) }
                .onEnded { onEnded(TouchDragValueCompat($0)) }
            if simultaneous {
                simultaneousGesture(gesture)
            } else {
                self.gesture(gesture)
            }
        }
    }
}

private struct TouchTrackingSurface: UIViewRepresentable {
    let circular: Bool
    let onChanged: @MainActor (TouchDragValueCompat) -> Void
    let onEnded: @MainActor (TouchDragValueCompat) -> Void

    func makeUIView(context: Context) -> TouchTrackingView {
        let view = TouchTrackingView()
        update(view)
        return view
    }

    func updateUIView(_ view: TouchTrackingView, context: Context) {
        update(view)
    }

    static func dismantleUIView(_ view: TouchTrackingView, coordinator: ()) {
        view.endTracking(cancelled: true)
    }

    private func update(_ view: TouchTrackingView) {
        view.circular = circular
        view.onChanged = onChanged
        view.onEnded = onEnded
    }
}

final class TouchTrackingView: UIView {
    var circular = false
    var onChanged: (@MainActor (TouchDragValueCompat) -> Void)?
    var onEnded: (@MainActor (TouchDragValueCompat) -> Void)?

    private weak var trackedTouch: UITouch?
    private var startLocation: CGPoint = .zero
    private var lastLocation: CGPoint = .zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        // One finger per control; other fingers go to other controls.
        isMultipleTouchEnabled = false
        isExclusiveTouch = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        guard bounds.contains(point) else { return false }
        guard circular else { return true }
        let radius = min(bounds.width, bounds.height) / 2
        return hypot(point.x - bounds.midX, point.y - bounds.midY) <= radius
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard trackedTouch == nil, let touch = touches.first else { return }
        trackedTouch = touch
        startLocation = touch.location(in: self)
        lastLocation = startLocation
        onChanged?(value())
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let tracked = trackedTouch, touches.contains(tracked) else { return }
        lastLocation = tracked.location(in: self)
        onChanged?(value())
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let tracked = trackedTouch, touches.contains(tracked) else { return }
        lastLocation = tracked.location(in: self)
        endTracking(cancelled: false)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let tracked = trackedTouch, touches.contains(tracked) else { return }
        endTracking(cancelled: true)
    }

    func endTracking(cancelled: Bool) {
        guard trackedTouch != nil else { return }
        trackedTouch = nil
        onEnded?(value())
    }

    private func value() -> TouchDragValueCompat {
        TouchDragValueCompat(startLocation: startLocation, location: lastLocation, time: Date())
    }
}

extension View {
    /// Multi-finger variant for the face-button cluster: reports the location of
    /// every finger currently down on this view (empty when all are lifted).
    func multiTouchCompat(
        circular: Bool = false,
        onTouches: @escaping @MainActor ([CGPoint]) -> Void
    ) -> some View {
        overlay(MultiTouchTrackingSurface(circular: circular, onTouches: onTouches))
    }
}

private struct MultiTouchTrackingSurface: UIViewRepresentable {
    let circular: Bool
    let onTouches: @MainActor ([CGPoint]) -> Void

    func makeUIView(context: Context) -> MultiTouchTrackingView {
        let view = MultiTouchTrackingView()
        view.circular = circular
        view.onTouches = onTouches
        return view
    }

    func updateUIView(_ view: MultiTouchTrackingView, context: Context) {
        view.circular = circular
        view.onTouches = onTouches
    }

    static func dismantleUIView(_ view: MultiTouchTrackingView, coordinator: ()) {
        view.releaseAll()
    }
}

final class MultiTouchTrackingView: UIView {
    var circular = false
    var onTouches: (@MainActor ([CGPoint]) -> Void)?
    private var tracked: [ObjectIdentifier: CGPoint] = [:]

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        isMultipleTouchEnabled = true
        isExclusiveTouch = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        guard bounds.contains(point) else { return false }
        guard circular else { return true }
        let radius = min(bounds.width, bounds.height) / 2
        return hypot(point.x - bounds.midX, point.y - bounds.midY) <= radius
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches { tracked[ObjectIdentifier(touch)] = touch.location(in: self) }
        report()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches where tracked[ObjectIdentifier(touch)] != nil {
            tracked[ObjectIdentifier(touch)] = touch.location(in: self)
        }
        report()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches { tracked[ObjectIdentifier(touch)] = nil }
        report()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches { tracked[ObjectIdentifier(touch)] = nil }
        report()
    }

    func releaseAll() {
        guard !tracked.isEmpty else { return }
        tracked.removeAll()
        report()
    }

    private func report() {
        onTouches?(Array(tracked.values))
    }
}
