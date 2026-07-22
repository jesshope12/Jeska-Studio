//
//  Jeska_StudioApp.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import SwiftUI

@main
struct Jeska_StudioApp: App {
    var body: some Scene {
        WindowGroup {
            StudioShellView()
                .frame(
                    minWidth: Theme.Window.minimumWidth,
                    minHeight: Theme.Window.minimumHeight
                )
        }
        .defaultSize(
            width: Theme.Window.defaultWidth,
            height: Theme.Window.defaultHeight
        )
        .commands {
            StudioCommands()
        }
    }
}
