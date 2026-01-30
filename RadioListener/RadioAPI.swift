//
//  RadioAPI.swift
//  RadioListener
//
//  Created by Apple on 2026/1/29.
//

import Foundation

class RadioAPI {
    static let shared = RadioAPI()
    
    private let baseURL = "https://de1.api.radio-browser.info/json/"
    
    // 获取中国省份列表（states）
    func fetchChineseProvinces() async throws -> [String] {
        let urlString = baseURL + "states/China"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        let states = try JSONDecoder().decode([StateResponse].self, from: data)
        return states.map { $0.name }.sorted()
    }
    
    // 获取电台列表（支持 country 或 state 查询）
    // 注意：对于省份，直接用 state=省份名 查询；对于港澳台/全国，用 country=xxx
    func fetchStations(query: String, isState: Bool = false, limit: Int = 50) async throws -> [RadioStation] {
        var urlComponents = URLComponents(string: baseURL + "stations/search")!
        
        if isState {
            urlComponents.queryItems = [
                URLQueryItem(name: "state", value: query),
                URLQueryItem(name: "limit", value: "\(limit)"),
                URLQueryItem(name: "order", value: "clickcount"),
                URLQueryItem(name: "reverse", value: "true")
            ]
        } else {
            urlComponents.queryItems = [
                URLQueryItem(name: "country", value: query),
                URLQueryItem(name: "limit", value: "\(limit)"),
                URLQueryItem(name: "order", value: "clickcount"),
                URLQueryItem(name: "reverse", value: "true")
            ]
        }
        
        guard let url = urlComponents.url else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let stations = try JSONDecoder().decode([RadioStation].self, from: data)
        return stations
    }
}

