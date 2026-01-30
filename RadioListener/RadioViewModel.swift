//
//  RadioViewModel.swift
//  RadioListener
//
//  Created by Apple on 2026/1/29.
//

import SwiftUI
import AVFoundation
import Combine

@MainActor
final class RadioViewModel: ObservableObject {
    
    // MARK: - Published Properties (View 绑定的状态)
    @Published var stations: [RadioStation] = []
    @Published var selectedRegion: String? = "中国内地"
    @Published var provinces: [String] = []
    
    @Published var isPlaying: Bool = false
    @Published var currentStation: RadioStation?  // 改为直接持有当前播放的 Station（更直观）
    @Published var nowPlayingTitle: String = "直播中..."
    
    // MARK: - Private
    private var currentPlayer: AVPlayer?
    private var currentIndex: Int?
    
    private let api = RadioAPI.shared
    
    // MARK: - Init & Lifecycle
    init() {
        Task { await loadProvinces() }
        Task { await loadStations() }
    }
    
    // MARK: - Data Loading
    func loadProvinces() async {
        guard provinces.isEmpty else { return }
        do {
            let fetched = try await api.fetchChineseProvinces()
            provinces = fetched.sorted()
        } catch {
            print("加载省份失败: \(error)")
        }
    }
    
    func loadStations() async {
        let query = regionToQuery(selectedRegion ?? "中国内地")
        do {
            let fetched = try await api.fetchStations(query: query)
            stations = fetched
        } catch {
            print("加载电台失败: \(error)")
        }
    }
    
    // MARK: - Playback
    func togglePlay(for station: RadioStation) {
        if currentStation?.id == station.id {
            if isPlaying {
                currentPlayer?.pause()
                isPlaying = false
            } else {
                currentPlayer?.play()
                isPlaying = true
            }
            return
        }
        
        // 切换新台
        stopPlayback()
        
        guard let url = URL(string: station.url) else { return }
        let player = AVPlayer(url: url)
        
        #if os(iOS)
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("AudioSession 错误: \(error)")
        }
        #endif
        
        player.play()
        currentPlayer = player
        currentStation = station
        currentIndex = stations.firstIndex { $0.id == station.id }
        isPlaying = true
        nowPlayingTitle = "直播中..."
    }
    
    func togglePlayPause() {
        if isPlaying {
            currentPlayer?.pause()
            isPlaying = false
        } else {
            currentPlayer?.play()
            isPlaying = true
        }
    }
    
    func playPrevious() {
        guard let idx = currentIndex, !stations.isEmpty else { return }
        let newIdx = (idx - 1 + stations.count) % stations.count
        togglePlay(for: stations[newIdx])
    }
    
    func playNext() {
        guard let idx = currentIndex, !stations.isEmpty else { return }
        let newIdx = (idx + 1) % stations.count
        togglePlay(for: stations[newIdx])
    }
    
    func stopPlayback() {
        currentPlayer?.pause()
        currentPlayer = nil
        currentStation = nil
        currentIndex = nil
        isPlaying = false
        nowPlayingTitle = "直播中..."
    }
    
    // MARK: - Helpers
    var regions: [String] {
        ["中国内地", "香港", "澳门", "台湾"] + provinces
    }
    
    private func regionToQuery(_ region: String) -> String {
        switch region {
        case "中国内地": return "China"
        case "香港": return "Hong Kong"
        case "澳门": return "Macau"
        case "台湾": return "Taiwan"
        default: return region  // 省份名
        }
    }
}
