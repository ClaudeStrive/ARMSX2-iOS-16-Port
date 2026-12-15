// iOS 16 stand-in for the Observation framework (@Observable / @Bindable), which
// only exists from iOS 17.
//
// Model classes that used @Observable now conform to ObservationShimObject and
// mark their stored properties @Tracked. Every write to a @Tracked property pings
// ObservationShim.shared, and every SwiftUI view holds it as an @ObservedObject,
// so any model change re-evaluates the views on screen. This is coarser than
// Observation's per-property tracking: it trades some extra body evaluations for
// not having to know which view reads which model. Needs proper testing,
// especially for performance on low-end devices.
import Combine
import Foundation
import SwiftUI

/// Marker for the former @Observable classes. Refines ObservableObject so views can
/// keep `$model.property` bindings through @ObservedObject (the old @Bindable use).
protocol ObservationShimObject: AnyObject, ObservableObject {}

/// Where a tracked property was declared, for the ping-storm log.
struct TrackedSite: Hashable {
    let file: StaticString
    let line: UInt

    static func == (lhs: TrackedSite, rhs: TrackedSite) -> Bool {
        lhs.line == rhs.line && lhs.file.utf8Start == rhs.file.utf8Start
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(UInt(bitPattern: file.utf8Start))
        hasher.combine(line)
    }
}

@MainActor
final class ObservationShim: ObservableObject {
    static let shared = ObservationShim()

    nonisolated private static let lock = NSLock()
    nonisolated(unsafe) private static var mainHopScheduled = false

    // Main-thread-only bookkeeping for ping storms (render -> write -> render).
    nonisolated(unsafe) private static var windowStart = CFAbsoluteTimeGetCurrent()
    nonisolated(unsafe) private static var windowPings = 0
    nonisolated(unsafe) private static var siteCounts: [TrackedSite: Int] = [:]

    /// Above this many pings per second the shim logs the hottest properties, to
    /// find render feedback loops.
    private nonisolated static let stormThreshold = 240

    private init() {}

    /// Called on every tracked write that changed a value, from any thread.
    ///
    /// The update is always sent on a later main-queue turn, never synchronously:
    /// the ping runs inside the property's setter, and SwiftUI can re-render
    /// synchronously from objectWillChange when it is mid-update (onChange, layout),
    /// so a view reading that same property would hit Swift's exclusive-access
    /// check and crash. The cost is that withAnimation around a model write does
    /// not animate on iOS 16.
    nonisolated static func ping(_ site: TrackedSite) {
        if Thread.isMainThread {
            noteMainPing(site)
        }
        scheduleMainHop()
    }

    nonisolated private static func noteMainPing(_ site: TrackedSite) {
        windowPings += 1
        siteCounts[site, default: 0] += 1
        let now = CFAbsoluteTimeGetCurrent()
        guard now - windowStart >= 1 else { return }
        let storming = windowPings > stormThreshold
        if storming {
            let top = siteCounts.sorted { $0.value > $1.value }.prefix(6)
                .map { "\($0.key.file):\($0.key.line)=\($0.value)" }
                .joined(separator: " ")
            fputs("@@SHIM_STORM@@ pings_per_s=\(windowPings) top=\(top)\n", stderr)
            fflush(stderr)
        }
        windowStart = now
        windowPings = 0
        siteCounts.removeAll(keepingCapacity: true)
    }

    /// Coalesce into one hop per main-queue turn.
    nonisolated private static func scheduleMainHop() {
        lock.lock()
        let alreadyScheduled = mainHopScheduled
        mainHopScheduled = true
        lock.unlock()
        if alreadyScheduled { return }
        DispatchQueue.main.async {
            lock.lock()
            mainHopScheduled = false
            lock.unlock()
            MainActor.assumeIsolated {
                shared.objectWillChange.send()
            }
        }
    }
}

/// Stored-property wrapper that notifies ObservationShim when the value changes.
///
/// Unlike Observation, every view re-renders on any ping, so a write of an equal
/// value (common in onAppear / geometry callbacks that run during rendering) must
/// not ping, or the UI can spin in a render -> write -> render loop.
@propertyWrapper
struct Tracked<Value> {
    private var storage: Value
    private let site: TrackedSite

    init(wrappedValue: Value, file: StaticString = #fileID, line: UInt = #line) {
        storage = wrappedValue
        site = TrackedSite(file: file, line: line)
    }

    var wrappedValue: Value {
        get { storage }
        set {
            let changed = !TrackedEquality.same(storage, newValue)
            storage = newValue
            if changed { ObservationShim.ping(site) }
        }
        // Keeps in-place mutation (array append, struct field set) a single
        // write instead of a copy, like a plain stored property.
        _modify {
            let old = storage
            yield &storage
            if !TrackedEquality.same(old, storage) { ObservationShim.ping(site) }
        }
    }
}

enum TrackedEquality {
    /// True only when both values are Equatable and equal. Non-Equatable values
    /// (classes, closures, tuples) always count as changed, like Observation.
    static func same<Value>(_ lhs: Value, _ rhs: Value) -> Bool {
        guard let lhs = lhs as? any Equatable else { return false }
        return lhs.isEqual(toAny: rhs)
    }
}

private extension Equatable {
    func isEqual(toAny other: Any) -> Bool {
        guard let other = other as? Self else { return false }
        return self == other
    }
}

extension Tracked: @unchecked Sendable where Value: Sendable {}
