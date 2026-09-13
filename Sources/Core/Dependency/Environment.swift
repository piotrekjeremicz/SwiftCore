//
//  Environment.swift
//  Core
//
//  Created by Piotrek Jeremicz on 28.10.2025.
//  Edited (Claude): 13/09/2026
//

public enum DependencyEnvironment {
    nonisolated(unsafe) public internal(set) static var container: Container?
    nonisolated(unsafe) private static var isBuilding = false

    public static func use(_ container: Container) {
        self.container = container
    }

    @discardableResult
    @MainActor
    public static func configureIfNeeded<M: Module>(with modules: M) -> Container {
        if let container { return container }
        precondition(
            !isBuilding,
            "DependencyEnvironment.configureIfNeeded called reentrantly — an Assembly must not resolve dependencies during registration"
        )
        isBuilding = true
        defer { isBuilding = false }

        let container = Container()
        CoreAssembly().register(in: container)
        modules.assemblies.assemble(container: container)
        use(container)
        return container
    }
}
