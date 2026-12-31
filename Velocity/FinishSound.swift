//
//  FinishSound.swift
//  Velocity
//

import AudioToolbox
import os

/// The short click for finishing a task (SPEC §8.6).
///
/// A system sound, made for short interface sounds: it follows the Ring/Silent switch, mixes with the user's music and
/// needs no audio session. Setting one up on every tap was slow enough for iOS to warn about.
enum FinishSound {
    static func play() {
        #if DEBUG
        // UI tests finish many tasks, and the simulator plays the click on the Mac.
        if UITestSetup.isActive { return }
        #endif
        guard let soundID else { return }
        AudioServicesPlaySystemSound(soundID)
    }

    /// Loaded on the first use, then kept. `nil` if it couldn't be loaded, which is logged once.
    private static let soundID: SystemSoundID? = {
        guard let url = Bundle.main.url(forResource: "FinishPop", withExtension: "caf") else {
            Logger.sound.error("FinishPop.caf isn't in the app")
            return nil
        }
        var soundID: SystemSoundID = 0
        let status = AudioServicesCreateSystemSoundID(url as CFURL, &soundID)
        guard status == noErr else {
            Logger.sound.error("Couldn't load FinishPop.caf: \(status, privacy: .public)")
            return nil
        }
        return soundID
    }()
}
