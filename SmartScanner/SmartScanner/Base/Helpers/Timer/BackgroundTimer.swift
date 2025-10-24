//
//  BackgroundTimer.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import Foundation

final class BackgroundTimer {
    private var timer: DispatchSourceTimer?

    func startCountdown(from start: CGFloat = 15, tick: @escaping (CGFloat) -> Void, completion: (() -> Void)? = nil) {
        stop() // остановим предыдущий таймер, если есть
        let startDate = Date()
        let newTimer = DispatchSource.makeTimerSource(queue: .main)
        newTimer.schedule(deadline: .now(), repeating: 0.1)
        newTimer.setEventHandler { [weak self] in
            let elapsed = CGFloat(Date().timeIntervalSince(startDate))
            let remaining = max(start - elapsed, 0)
            tick(remaining)
            if remaining <= 0 {
                self?.timer?.cancel()
                self?.timer = nil
                completion?()
            }
        }
        newTimer.resume()
        timer = newTimer
    }

    func stop() {
        timer?.cancel()
        timer = nil
    }
}
