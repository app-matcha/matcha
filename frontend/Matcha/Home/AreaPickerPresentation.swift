//
//  AreaPickerPresentation.swift
//  Matcha
//

/// Whether Home shows the area picker, and the location alert that waits for the picker to finish closing: an
/// alert presented while a sheet is still being dismissed is dropped.
struct AreaPickerPresentation {
    var isPresented = false
    var isLocationDenied = false

    /// True from when the picker opens until its dismissal finishes, which can be after `isPresented` turns false.
    private(set) var isOnScreen = false
    private var isLocationDeniedPending = false

    mutating func open() {
        isPresented = true
        isOnScreen = true
    }

    /// Home calls this once the picker has finished closing.
    mutating func didDismiss() {
        isOnScreen = false
        if isLocationDeniedPending {
            isLocationDeniedPending = false
            isLocationDenied = true
        }
    }

    mutating func showLocationDenied() {
        if isOnScreen {
            isLocationDeniedPending = true
        } else {
            isLocationDenied = true
        }
    }
}
