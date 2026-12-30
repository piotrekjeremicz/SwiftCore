//
//  DestinableViewModifier.swift
//  Core
//
//  Created by Piotrek Jeremicz on 15.12.2025.
//

import SwiftUI

struct DestinableViewModifier<Navigator, Destination>: ViewModifier where Navigator: Destinable, Destination: View {
    typealias DestinationContent = (Navigator.Destination) -> Destination

    let onDismiss: VoidClosure?
    let destinationContent: DestinationContent
    @Binding var navigator: Navigator

    @State private var isSheetPresented = false
    @State private var isFullScreenCoverPresented = false

    @Environment(\.deeplinkParentKey) private var deeplinkParentKey

    public func body(content: Content) -> some View {
        content
            .fullScreenPresentation(
                isPresented: $isFullScreenCoverPresented,
                onDismiss: performDismiss,
                content: {
                    if let destination = navigator.destination {
                        destinationContent(destination)
                            .id(destination)
                    } else {
                        EmptyView()
                    }
                }
            )
            .sheet(
                isPresented: $isSheetPresented,
                onDismiss: performDismiss,
                content: {
                    if let destination = navigator.destination {
                        destinationContent(destination)
                            .id(destination)
                    } else {
                        EmptyView()
                    }
                }
            )
            .onChange(of: navigator.destination) { _, newValue in
                guard let presentationStyle = newValue?.preferredPresentationStyle else {
                    isSheetPresented = false
                    isFullScreenCoverPresented = false
                    return
                }

                switch presentationStyle {
                case .automatic, .fullScreen:
                    isSheetPresented = false
                    isFullScreenCoverPresented = true
                case .sheet:
                    isSheetPresented = true
                    isFullScreenCoverPresented = false
                }
            }
            .environment(\.deeplinkType, .attached(to: deeplinkParentKey))
    }

    func performDismiss() {
        navigator.destination = nil
        onDismiss?()
    }
}

private extension View {
    func fullScreenPresentation<Cover: View>(
        isPresented: Binding<Bool>,
        onDismiss: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Cover
    ) -> some View {
        #if os(macOS)
        sheet(isPresented: isPresented, onDismiss: onDismiss, content: content)
        #else
        fullScreenCover(isPresented: isPresented, onDismiss: onDismiss, content: content)
        #endif
    }
}

public extension View {
    func destination<Navigator: Destinable, Destination: View>(
        navigator: Binding<Navigator>,
        onDismiss: VoidClosure? = nil,
        @ViewBuilder content: @escaping (Navigator.Destination) -> Destination
    ) -> some View {
        modifier(
            DestinableViewModifier(
                onDismiss: onDismiss,
                destinationContent: content,
                navigator: navigator
            )
        )
    }
}
