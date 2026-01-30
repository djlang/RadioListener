//
//  RadioStation.swift
//  RadioListener
//
//  Created by Apple on 2026/1/29.
//

import Foundation

struct RadioStation: Identifiable, Codable {
    let id: UUID = UUID()  // 本地生成ID
    let name: String
    let url: String  // stream URL
    let country: String
    let tags: String?  // 可选标签，如"news,music"
    let favicon: String?  // 新增！URL to logo/favicon
    
    enum CodingKeys: String, CodingKey {
        case name = "name"
        case url = "url_resolved"  // Radio Browser的resolved URL
        case country = "country"
        case tags = "tags"
        case favicon = "favicon"   // 匹配 API 的键
    }
}

struct StateResponse: Codable {
    let name: String
    // 可选：let country: String?
}
