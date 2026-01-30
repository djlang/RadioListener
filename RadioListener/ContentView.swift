//
//  ContentView.swift
//  RadioListener
//
//  Created by Apple on 2026/1/29.
//

import SwiftUI
import AVFoundation

struct ContentView: View {
    @StateObject private var viewModel = RadioViewModel()
    
    var body: some View {
        NavigationSplitView {
            // 左侧 Sidebar：地区选择
            List(selection: $viewModel.selectedRegion) {
                ForEach(viewModel.regions, id: \.self) { region in
                    Text(region == "中国内地" ? "中国内地（全国）" : region)
                        .tag(region)
                }
            }
            .navigationTitle("地区")
        } detail: {
            // 右侧：电台列表 + 底部控制条
            VStack(spacing: 0) {
                List(viewModel.stations) { station in
                    HStack {
                        // Logo / Favicon
                        if let faviconURL = station.favicon, !faviconURL.isEmpty,
                           let url = URL(string: faviconURL) {
                            AsyncImage(url: url) { image in
                                image
                                    .resizable()
                                    .scaledToFit()
                            } placeholder: {
                                Image(systemName: "radio")
                                    .foregroundColor(.gray)
                            }
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 1))
                        } else {
                            Image(systemName: "radio")
                                .frame(width: 40, height: 40)
                                .foregroundColor(.gray)
                        }
                        
                        Text(station.name)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Button {
                            viewModel.togglePlay(for: station)
                        } label: {
                            Image(systemName: viewModel.currentStation?.id == station.id && viewModel.isPlaying
                                  ? "pause.circle.fill" : "play.circle.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .refreshable {
                    await viewModel.loadStations()
                }
                
                // 底部播放控制条 - 只在有当前播放电台时显示
                if let station = viewModel.currentStation {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 12) {
                            // 当前电台 logo
                            if let faviconURL = station.favicon, !faviconURL.isEmpty,
                               let url = URL(string: faviconURL) {
                                AsyncImage(url: url) { image in
                                    image
                                        .resizable()
                                        .scaledToFit()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 60, height: 60)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            } else {
                                Image(systemName: "radio")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 60, height: 60)
                                    .foregroundColor(.gray)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(station.name)
                                    .font(.headline)
                                    .lineLimit(1)
                                
                                Text(viewModel.nowPlayingTitle)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        HStack(spacing: 40) {
                            Button {
                                viewModel.playPrevious()
                            } label: {
                                Image(systemName: "backward.fill")
                                    .font(.title2)
                            }
                            
                            Button {
                                viewModel.togglePlayPause()
                            } label: {
                                Image(systemName: viewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.system(size: 44))
                                    .foregroundColor(.blue)
                            }
                            
                            Button {
                                viewModel.playNext()
                            } label: {
                                Image(systemName: "forward.fill")
                                    .font(.title2)
                            }
                        }
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                    }
                    .background(Color(UIColor.systemBackground))
                    .overlay(alignment: .top) {
                        Divider()
                    }
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: -2)
                }
            }
            .navigationTitle(viewModel.selectedRegion ?? "中国内地")
        }
        .onChange(of: viewModel.selectedRegion) { _ in
            Task {
                await viewModel.loadStations()
            }
        }
        .task {
            // 初始加载（ViewModel init 里已处理，但这里可加额外逻辑）
        }
    }
}

// 可选：把底部控制条抽成独立子视图（保持 ContentView 更简洁）
struct PlayerControlsView: View {
    @ObservedObject var viewModel: RadioViewModel
    let station: RadioStation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                // logo
                if let faviconURL = station.favicon, !faviconURL.isEmpty,
                   let url = URL(string: faviconURL) {
                    AsyncImage(url: url) { image in
                        image.resizable().scaledToFit()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    Image(systemName: "radio")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .foregroundColor(.gray)
                }
                
                VStack(alignment: .leading) {
                    Text(station.name).font(.headline).lineLimit(1)
                    Text(viewModel.nowPlayingTitle).font(.subheadline).foregroundColor(.secondary).lineLimit(1)
                }
                Spacer()
            }
            .padding(.horizontal).padding(.top, 8)
            
            HStack(spacing: 40) {
                Button { viewModel.playPrevious() } label: {
                    Image(systemName: "backward.fill").font(.title2)
                }
                
                Button { viewModel.togglePlayPause() } label: {
                    Image(systemName: viewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 44))
                        .foregroundColor(.blue)
                }
                
                Button { viewModel.playNext() } label: {
                    Image(systemName: "forward.fill").font(.title2)
                }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
        }
        .background(Color(UIColor.systemBackground))
        .overlay(alignment: .top) { Divider() }
        .shadow(radius: 4, y: -2)
    }
}

#Preview {
    ContentView()
}
