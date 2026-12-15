// iOS 16 fallbacks for SwiftUI modifiers and views that only exist from iOS 17.
// On iOS 17+ each helper forwards to the real API; on iOS 16 it either uses the
// closest older equivalent or leaves the view unchanged (purely cosmetic
// features). Needs proper testing on a real iOS 16 device.
import SwiftUI
import UIKit

/// Replacement for `Bindable(model).property` on the former @Observable models.
@dynamicMemberLookup
struct ShimBindable<Value: AnyObject> {
    let value: Value

    init(_ value: Value) {
        self.value = value
    }

    subscript<T>(dynamicMember keyPath: ReferenceWritableKeyPath<Value, T>) -> Binding<T> {
        let value = self.value
        return Binding(
            get: { value[keyPath: keyPath] },
            set: { value[keyPath: keyPath] = $0 }
        )
    }
}

enum ContentMarginPlacementCompat {
    case automatic
    case scrollContent
    case scrollIndicators

    @available(iOS 17.0, *)
    var placement: ContentMarginPlacement {
        switch self {
        case .automatic: return .automatic
        case .scrollContent: return .scrollContent
        case .scrollIndicators: return .scrollIndicators
        }
    }
}

extension View {
    @ViewBuilder
    func focusEffectDisabledCompat(_ disabled: Bool = true) -> some View {
        if #available(iOS 17.0, *) {
            focusEffectDisabled(disabled)
        } else {
            self
        }
    }

    @ViewBuilder
    func focusableCompat(_ isFocusable: Bool = true) -> some View {
        if #available(iOS 17.0, *) {
            focusable(isFocusable)
        } else {
            self
        }
    }

    /// iOS 16 has no content margins; the content keeps its default insets there.
    @ViewBuilder
    func contentMarginsCompat(
        _ edges: Edge.Set = .all,
        _ length: CGFloat?,
        for placement: ContentMarginPlacementCompat = .automatic
    ) -> some View {
        if #available(iOS 17.0, *) {
            contentMargins(edges, length, for: placement.placement)
        } else {
            self
        }
    }

    @ViewBuilder
    func listSectionSpacingCompat(_ spacing: CGFloat) -> some View {
        if #available(iOS 17.0, *) {
            listSectionSpacing(spacing)
        } else {
            self
        }
    }

    @ViewBuilder
    func scrollTargetLayoutCompat() -> some View {
        if #available(iOS 17.0, *) {
            scrollTargetLayout()
        } else {
            self
        }
    }

    @ViewBuilder
    func buttonRepeatBehaviorCompat(_ enabled: Bool) -> some View {
        if #available(iOS 17.0, *) {
            buttonRepeatBehavior(enabled ? .enabled : .disabled)
        } else {
            self
        }
    }

    @ViewBuilder
    func circleButtonBorderShapeCompat() -> some View {
        if #available(iOS 17.0, *) {
            buttonBorderShape(.circle)
        } else {
            buttonBorderShape(.capsule)
        }
    }

    /// `.contentTransition(.symbolEffect(.replace))`; plain cross-fade on iOS 16.
    @ViewBuilder
    func symbolReplaceTransitionCompat() -> some View {
        if #available(iOS 17.0, *) {
            contentTransition(.symbolEffect(.replace))
        } else {
            self
        }
    }

    /// `.contentTransition(.symbolEffect).symbolEffect(.bounce, value:)`; no bounce on iOS 16.
    @ViewBuilder
    func symbolBounceCompat<V: Equatable>(value: V) -> some View {
        if #available(iOS 17.0, *) {
            contentTransition(.symbolEffect).symbolEffect(.bounce, value: value)
        } else {
            self
        }
    }

    /// `.coordinateSpace(.named(name))` from iOS 17, `.coordinateSpace(name:)` before.
    @ViewBuilder
    func namedCoordinateSpaceCompat<N: Hashable>(_ name: N) -> some View {
        if #available(iOS 17.0, *) {
            coordinateSpace(.named(name))
        } else {
            coordinateSpace(name: name)
        }
    }
}

extension View {
    /// iOS 17's `navigationDestination(item:destination:)`, built on the iOS 16
    /// `isPresented:` variant.
    @ViewBuilder
    func navigationDestinationCompat<D: Hashable, C: View>(
        item: Binding<D?>,
        @ViewBuilder destination: @escaping (D) -> C
    ) -> some View {
        if #available(iOS 17.0, *) {
            navigationDestination(item: item, destination: destination)
        } else {
            navigationDestination(
                isPresented: Binding(
                    get: { item.wrappedValue != nil },
                    set: { if !$0 { item.wrappedValue = nil } }
                )
            ) {
                if let value = item.wrappedValue {
                    destination(value)
                }
            }
        }
    }
}

extension Shape {
    /// iOS 17 lets `.fill(...)` be followed by `.stroke(...)` on a shape. This draws
    /// the same thing on iOS 16 by layering a stroked copy over the filled one.
    func fillAndStrokeCompat<F: ShapeStyle, S: ShapeStyle>(
        _ fillStyle: F,
        _ strokeStyle: S,
        lineWidth: CGFloat = 1
    ) -> some View {
        ZStack {
            self.fill(fillStyle)
            self.stroke(strokeStyle, lineWidth: lineWidth)
        }
    }
}

/// Stand-in for iOS 17's ContentUnavailableView(_:systemImage:description:).
struct ContentUnavailableCompat: View {
    @ObservedObject private var observationShim = ObservationShim.shared
    let title: String
    let systemImage: String
    let description: Text?

    init(_ title: String, systemImage: String, description: Text? = nil) {
        self.title = title
        self.systemImage = systemImage
        self.description = description
    }

    var body: some View {
        if #available(iOS 17.0, *) {
            ContentUnavailableView(title, systemImage: systemImage, description: description)
        } else {
            VStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 44))
                    .foregroundStyle(.secondary)
                Text(title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                if let description {
                    description
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

enum AccessibilityAnnouncementCompat {
    static func post(_ message: String) {
        Task { @MainActor in
            UIAccessibility.post(notification: .announcement, argument: message)
        }
    }
}
