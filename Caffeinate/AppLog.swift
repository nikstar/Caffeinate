import OSLog

enum AppLog {
    private static let subsystem = "me.nikstar.Caffeinate"
    static let power = Logger(subsystem: subsystem, category: "Power")
    static let state = Logger(subsystem: subsystem, category: "State")
    static let login = Logger(subsystem: subsystem, category: "Login")
}
