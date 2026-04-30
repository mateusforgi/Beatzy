//
//  AppServices.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import Foundation

extension AppServices {
    struct Services {
        var musicService: MusicServiceProtocol!
        var dataManager: DataManagerProtocol!
    }
}

final class AppServices: @unchecked Sendable {

    // Services are set only during app initialization, so there is no risk of a data race.
    static nonisolated(unsafe) private var services = Services()

    private init() {}

    static func register<T>(_ key: WritableKeyPath<Services, T>, newValue: T) {
        services.self[keyPath: key] = newValue
    }

    static func resolve<T>(_ key: WritableKeyPath<Services, T>) -> T {
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] != nil {
            startMock()
        }
        return services[keyPath: key]
    }

    @MainActor
    static func start() {
        AppServices.register(\.musicService, newValue: iTunesService())
        AppServices.register(\.dataManager, newValue: DataManager())
    }

    private static func startMock() {
        AppServices.register(\.musicService, newValue: MockiTunesService())
        AppServices.register(\.dataManager, newValue: MockDataManager())
    }
}

@propertyWrapper
struct AppService<T>: @unchecked Sendable {
    private let keyPath: WritableKeyPath<AppServices.Services, T>

    init(_ keyPath: WritableKeyPath<AppServices.Services, T>) {
        self.keyPath = keyPath
    }

    var wrappedValue: T {
        AppServices.resolve(keyPath)
    }
}
