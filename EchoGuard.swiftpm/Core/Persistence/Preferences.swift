import Foundation

protocol PreferencesStore {
    func bool(forKey key: String) -> Bool?
    func set(_ value: Bool, forKey key: String)
}

struct LocalPreferences: PreferencesStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func bool(forKey key: String) -> Bool? {
        defaults.object(forKey: key) as? Bool
    }

    func set(_ value: Bool, forKey key: String) {
        defaults.set(value, forKey: key)
    }
}
