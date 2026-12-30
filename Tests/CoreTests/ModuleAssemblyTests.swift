//
//  ModuleAssemblyTests.swift
//  Core
//
//  Created by Piotrek Jeremicz on 28.12.2026.
//

import Testing
@testable import Core

@Suite struct ModuleAssemblyTests {
    @Test func `modules assemble in declaration order`() {
        let recorder = AssemblyRecorder()
        let container = Container()
        CoreAssembly().register(in: container)

        let modules = makeModules {
            RecordingModule(name: "first", recorder: recorder)
            RecordingModule(name: "second", recorder: recorder)
            RecordingModule(name: "third", recorder: recorder)
        }
        modules.assemblies.assemble(container: container)

        #expect(recorder.names == ["first", "second", "third"])
    }

    private func makeModules<M: Module>(@ModuleBuilder _ modules: () -> M) -> M {
        modules()
    }
}

private final class AssemblyRecorder {
    private(set) var names: [String] = []

    func record(_ name: String) {
        names.append(name)
    }
}

private struct RecordingAssembly: Assembly {
    let name: String
    let recorder: AssemblyRecorder

    func register(in container: Container) {
        recorder.record(name)
    }
}

private struct RecordingModule: Module {
    let name: String
    let recorder: AssemblyRecorder

    var assemblies: some Assembly {
        RecordingAssembly(name: name, recorder: recorder)
    }
}
