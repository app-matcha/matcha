//
//  EnvironmentValues+SelectedTab.swift
//  Matcha
//

import SwiftUI

extension EnvironmentValues {
    @Entry var selectedTab: Binding<MainTab> = .constant(.home)
}
