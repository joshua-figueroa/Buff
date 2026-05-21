//
//  BuffApp.swift
//  Buff
//
//  Created by Joshua Figueroa on 5/21/26.
//

import SwiftUI

@main
struct BuffApp: App {
    @State private var blocker = InputBlocker()

    var body: some Scene {
        MenuBarExtra {
            ContentView(blocker: blocker)
        } label: {
            Image("MenuBarIcon")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)
        }
        .menuBarExtraStyle(.window)
    }
}
