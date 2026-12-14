// iOS 16 backport of the iOS 17 `onChange(of:initial:_:)` overloads.
// On iOS 17+ this forwards to SwiftUI; on iOS 16 it tracks the previous value
// itself and calls the action with (old, new) like the iOS 17 API does.
// Needs proper testing on a real iOS 16 device.
import SwiftUI

extension View {
    func onChangeCompat<V: Equatable>(
        of value: V,
        initial: Bool = false,
        _ action: @escaping () -> Void
    ) -> some View {
        modifier(OnChangeCompatModifier(value: value, initial: initial) { _, _ in action() })
    }

    func onChangeCompat<V: Equatable>(
        of value: V,
        initial: Bool = false,
        _ action: @escaping (_ oldValue: V, _ newValue: V) -> Void
    ) -> some View {
        modifier(OnChangeCompatModifier(value: value, initial: initial, action: action))
    }
}

private struct OnChangeCompatModifier<V: Equatable>: ViewModifier {
    let value: V
    let initial: Bool
    let action: (V, V) -> Void

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.onChange(of: value, initial: initial, action)
        } else {
            content.modifier(LegacyOnChangeModifier(value: value, initial: initial, action: action))
        }
    }
}

private struct LegacyOnChangeModifier<V: Equatable>: ViewModifier {
    let value: V
    let initial: Bool
    let action: (V, V) -> Void

    @State private var previous: V?

    func body(content: Content) -> some View {
        content
            .onAppear {
                guard previous == nil else { return }
                previous = value
                if initial { action(value, value) }
            }
            .onChange(of: value) { newValue in
                let old = previous ?? newValue
                previous = newValue
                action(old, newValue)
            }
    }
}
