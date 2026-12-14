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

@MainActor
final class ObservationShim: ObservableObject {
    static let shared = ObservationShim()

    nonisolated private static let lock = NSLock()
    nonisolated(unsafe) private static var mainHopScheduled = false

    private init() {}

    /// Called on every tracked write, from any thread.
    nonisolated static func ping() {
        if Thread.isMainThread {
            MainActor.assumeIsolated {
                shared.objectWillChange.send()
            }
            return
        }
        // Off the main thread: coalesce into one hop per main-queue turn.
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

/// Stored-property wrapper that notifies ObservationShim when the value is written.
@propertyWrapper
struct Tracked<Value> {
    private var storage: Value

    init(wrappedValue: Value) {
        storage = wrappedValue
    }

    var wrappedValue: Value {
        get { storage }
        set {
            ObservationShim.ping()
            storage = newValue
        }
        // Keeps in-place mutation (array append, struct field set) a single
        // write instead of a copy, like a plain stored property.
        _modify {
            ObservationShim.ping()
            yield &storage
        }
    }
}

extension Tracked: @unchecked Sendable where Value: Sendable {}
