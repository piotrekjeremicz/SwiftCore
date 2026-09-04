//
//  RoutableViewModifier.swift
//  Core
//
//  Created by Piotrek Jeremicz on 19/04/2026.
//

import SwiftUI

struct RoutableViewModifier<Navigator, Destination>: ViewModifier where Navigator: Routable, Destination: View {
    typealias RouteContent = (Navigator.Route) -> Destination

    let onDismiss: VoidClosure?
    let routeContent: RouteContent

    @Binding var navigator: Navigator
    @Environment(\.deeplinkParentKey) private var deeplinkParentKey
    @Dependency private var registrar: DeeplinkRegistrar

    public func body(content: Content) -> some View {
        content
            .navigationDestination(for: Navigator.Route.self) { item in
                routeContent(item)
                    .environment(\.deeplinkParentKey, DeeplinkSegment.key(for: item))
                    .environment(\.deeplinkType, .stack(in: deeplinkParentKey))
            }
            .onChange(of: navigator.route) { oldValue, newValue in
                syncDeeplinkTree(from: oldValue, to: newValue)
            }
    }

    private func syncDeeplinkTree(from oldRoute: [Navigator.Route], to newRoute: [Navigator.Route]) {
        let commonCount = zip(oldRoute, newRoute).prefix(while: { $0.0 == $0.1 }).count

        for item in oldRoute[commonCount...].reversed() {
            registrar.unregister(DeeplinkSegment.key(for: item))
        }

        for index in commonCount..<newRoute.count {
            let parentKey = index == 0 ? deeplinkParentKey : DeeplinkSegment.key(for: newRoute[index - 1])
            registrar.registrer(DeeplinkSegment.key(for: newRoute[index]), for: .stack(in: parentKey))
        }
    }
}

public extension View {
    func stack<Navigator: Routable, Destination: View>(
        navigator: Binding<Navigator>,
        onDismiss: VoidClosure? = nil,
        @ViewBuilder content: @escaping (Navigator.Route) -> Destination
    ) -> some View {
        modifier(
            RoutableViewModifier(
                onDismiss: onDismiss,
                routeContent: content,
                navigator: navigator
            )
        )
    }
}

/// Stable segment key for a stack route item: the bare enum case name kebab-cased —
/// `feedbackDetail(FeedbackItem(...))` → `feedback-detail`. Values without a case label (plain
/// enums, non-enums) fall back to their description.
///
/// When the associated value is a `Payload` (e.g. `ModelReference<FeedbackItem>`), its `id` is
/// appended the same way `DeeplinkRegistrar.key(for:payload:)` builds the *expected* key for a
/// deeplink hop (`"\(node.segmentKey):\(payload.id)"`) — the two must stay symmetric, or a
/// payload-carrying stack push registers under a different key than any deeplink walk will ever
/// look for, and `step(from:to:payload:)` times out silently (3s, no crash, just no navigation).
/// Confirmed via `Coordinator.identifier` (`Coordinator.swift`), which already does the same
/// `payload.id` suffixing for attached/destination screens — this keeps stack routes consistent
/// with that existing, working precedent instead of being the one path that drops the id.
enum DeeplinkSegment {
    static func key(for item: some Hashable) -> String {
        guard let child = Mirror(reflecting: item).children.first else {
            return "\(item)".kebabCased
        }

        let base = (child.label ?? "\(item)").kebabCased

        if let payload = child.value as? any Payload {
            return "\(base):\(payload.id)"
        }

        return base
    }
}
