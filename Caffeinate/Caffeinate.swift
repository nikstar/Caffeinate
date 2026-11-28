//
//  Caffeinate.swift
//  Caffeinate
//
//  Created by Nikita Starshinov on 16/11/2017.
//  Copyright © 2017 Nikita Starshinov. All rights reserved.
//

import Foundation

final class Caffeinate {
    private let state: ObservableState
    private var process: Process? = nil
    private var stateObservation: ObservableState.Observation?
    private var observer: NSObjectProtocol? = nil

    init(state: ObservableState) {
        self.state = state
        stateObservation = state.observe { [weak self] state in
            guard let self else {
                return
            }

            AppLog.power.debug("Sleep prevention active: \(state.isActive), keep display on: \(state.settings.keepScreenOn)")
            if state.isActive {
                self.start(settings: state.settings)
            } else {
                self.forceStop()
            }
        }
    }

    deinit {
        forceStop()
    }

    private func start(settings: Settings) {
        forceStop()

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        process.arguments = []

        if settings.keepScreenOn {
            process.arguments?.append("-d")
        }
        if let timeout = settings.timeout {
            process.arguments?.append(contentsOf: ["-t", "\(timeout)"])
        }

        do {
            try process.run()
        } catch {
            AppLog.power.error("Could not start caffeinate: \(error)")
            state.update(\.isActive, false)
            return
        }

        self.process = process
        watchForTermination()
    }

    func forceStop() {
        stopWatchingForTermination()
        guard let p = process else { return }
        defer {
            process = nil
        }
        guard p.isRunning else {
            AppLog.power.debug("caffeinate already exited with status \(p.terminationStatus)")
            return
        }
        p.terminate()
        p.waitUntilExit()
        AppLog.power.debug("Stopped caffeinate with status \(p.terminationStatus)")
    }

    func processDidTerminate() {
        state.update(\State.isActive, false)
    }

    private func watchForTermination() {
        guard let process = self.process else {
            return
        }

        observer = NotificationCenter.default.addObserver(
            forName: Process.didTerminateNotification,
            object: process,
            queue: .main
        ) { [weak self] _ in
            AppLog.power.debug("caffeinate finished")
            self?.processDidTerminate()
            self?.stopWatchingForTermination()
        }
    }

    private func stopWatchingForTermination() {
        if let o = self.observer {
            NotificationCenter.default.removeObserver(o)
            self.observer = nil
        }
    }
}
