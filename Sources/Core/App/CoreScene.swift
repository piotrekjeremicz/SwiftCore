//
//  CoreScene.swift
//  Core
//
//  Created by Piotrek Jeremicz on 23.10.2025.
//  Edited (Claude): 13/09/2026
//

import SwiftUI

public struct CoreScene<Content: Scene>: Scene {
    private let content: Content

    public init(@SceneBuilder _ content: @escaping () -> Content) {
        self.content = content()
    }

    public var body: some Scene {
        content
    }
}
