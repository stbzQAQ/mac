//
//  AudioService.swift
//  随身记单词
//
//  音频服务：基于 AVFoundation
//  - AVSpeechSynthesizer 实现单词原声朗读，支持 1~N 次循环
//  - AVAudioPlayer 支持播放本地音频文件（若词库附带 mp3）
//  通过 delegate 在每次朗读结束后决定是否继续循环。
//

import AVFoundation

final class AudioService: NSObject, AVSpeechSynthesizerDelegate {

    static let shared = AudioService()

    private let synthesizer = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?

    private var remainingLoops = 0
    private var currentText = ""
    private var currentLanguage = "en-US"

    private override init() {
        super.init()
        synthesizer.delegate = self
        // 允许在静音键打开时也能朗读，符合学习类 App 的使用场景
        do {
            try AudioCompat.configurePlaybackSession()
        } catch {
            print("[AudioService] 音频会话配置失败: \(error)")
        }
    }

    // MARK: - 语音合成

    /// 朗读单词
    /// - Parameters:
    ///   - text: 要朗读的文本
    ///   - loops: 循环次数（1 表示只读一遍）
    func speak(_ text: String, loops: Int = 1, language: String = "en-US") {
        let content = text.trimmed()
        guard !content.isEmpty else { return }
        stop()

        currentText = content
        currentLanguage = language
        remainingLoops = max(loops, 1)
        speakOnce()
    }

    private func speakOnce() {
        guard remainingLoops > 0 else { return }
        remainingLoops -= 1

        let utterance = AVSpeechUtterance(string: currentText)
        utterance.voice = AVSpeechSynthesisVoice(language: currentLanguage)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.85
        utterance.pitchMultiplier = 1.0
        utterance.postUtteranceDelay = 0.15
        synthesizer.speak(utterance)
    }

    func stop() {
        remainingLoops = 0
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        player?.stop()
        player = nil
    }

    // MARK: - 本地音频

    /// 播放沙盒或 Bundle 中的音频文件，loop 为 true 时无限循环
    @discardableResult
    func playAudio(at url: URL, loop: Bool = false) -> Bool {
        stop()
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = loop ? -1 : 0
            player?.prepareToPlay()
            return player?.play() ?? false
        } catch {
            print("[AudioService] 播放失败: \(error)")
            return false
        }
    }

    var isPlaying: Bool {
        return synthesizer.isSpeaking || (player?.isPlaying ?? false)
    }

    // MARK: - AVSpeechSynthesizerDelegate

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        // 还有剩余循环次数则继续
        if remainingLoops > 0 {
            speakOnce()
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        remainingLoops = 0
    }
}
