import AVFoundation
import SwiftUI

@main
struct RetroIPodApp: App {
    init() {
        // .playback keeps audio going with the silent switch on, in the
        // background and on the lock screen (with UIBackgroundModes=audio).
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
    }

    var body: some Scene {
        WindowGroup {
            PlayerWebView()
                .ignoresSafeArea()
                .background(Color(red: 11 / 255, green: 12 / 255, blue: 13 / 255))
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
    }
}
