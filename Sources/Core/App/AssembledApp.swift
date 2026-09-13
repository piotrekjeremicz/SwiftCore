//
//  AssembledApp.swift
//  Core
//
//  Created by Piotrek Jeremicz on 21.10.2025.
//  Edited (Claude): 13/09/2026
//

import SwiftUI

public protocol AssembledApp: App {
    associatedtype Factor: Module
    associatedtype AppScene: Scene

    @SceneBuilder @MainActor @preconcurrency var scenes: AppScene { get }

    @ModuleBuilder static var modules: Factor { get }
}

public extension AssembledApp {
    static var modules: some Module { EmptyModule() }

    @discardableResult
    @MainActor
    static func assembleModules() -> Container {
        DependencyEnvironment.configureIfNeeded(with: modules)
    }

    var body: some Scene {
        Self.assembleModules()
        return CoreScene { scenes }
    }
}
