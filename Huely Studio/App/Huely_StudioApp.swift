//
//  Huely_StudioApp.swift
//  Huely Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import SwiftUI

@main
struct Huely_StudioApp: App {
    var body: some Scene {
        WindowGroup {
            GeneratorWorkspace()
                .frame(
                    minWidth: Theme.Window.minimumWidth,
                    minHeight: Theme.Window.minimumHeight
                )
        }
        .defaultSize(
            width: Theme.Window.defaultWidth,
            height: Theme.Window.defaultHeight
        )
    }
}
