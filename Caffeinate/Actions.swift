import Foundation

func sleepDisplay() {
    runPmset(["displaysleepnow"])
}

func sleep() {
    runPmset(["sleepnow"])
}

private func runPmset(_ arguments: [String]) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
    process.arguments = arguments

    do {
        try process.run()
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            AppLog.power.error("pmset \(arguments.joined(separator: " "), privacy: .public) exited with status \(process.terminationStatus)")
        }
    } catch {
        AppLog.power.error("Could not run pmset: \(error)")
    }
}
