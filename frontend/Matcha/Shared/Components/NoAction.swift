//
//  NoAction.swift
//  Matcha
//

/// The action of a control that does nothing on purpose: a loading placeholder that can't be used yet, or a preview
/// with nowhere to go. Pass it by name, as `onOpen: NoAction.run`, so the intent shows where an empty closure would
/// hide it.
enum NoAction {
    static func run() {
        // Nothing to do: the control is a placeholder.
    }

    static func run<Value>(_: Value) {
        // Nothing to do: the control is a placeholder.
    }

    static func run<First, Second>(_: First, _: Second) {
        // Nothing to do: the control is a placeholder.
    }
}
