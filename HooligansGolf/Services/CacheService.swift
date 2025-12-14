//
//  CacheService.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class CacheService: ObservableObject {
    static let shared = CacheService()
    
    // MARK: - Cache Storage
    private var memoryCache: [String: CacheEntry] = [:]
    private var diskCache = DiskCache()
    
    // MARK: - Cache Configuration
    private let maxMemorySize = 50 * 1024 * 1024 // 50MB
    private let maxDiskSize = 100 * 1024 * 1024 // 100MB
    private let defaultExpirationTime: TimeInterval = 3600 // 1 hora
    
    // MARK: - Cache Statistics
    @Published var cacheHitRate: Double = 0.0
    @Published var totalRequests: Int = 0
    @Published var cacheHits: Int = 0
    @Published var memoryUsage: Int64 = 0
    @Published var diskUsage: Int64 = 0
    
    private init() {
        loadCacheStatistics()
        startCleanupTimer()
    }
    
    // MARK: - Public Methods
    
    func cache<T: Codable>(_ object: T, forKey key: String, expirationTime: TimeInterval? = nil) {
        let entry = CacheEntry(
            data: AnyCodable(object),
            timestamp: Date(),
            expirationTime: expirationTime ?? defaultExpirationTime,
            size: estimateSize(of: object)
        )
        
        // Guardar en memoria
        memoryCache[key] = entry
        updateMemoryUsage()
        
        // Guardar en disco
        Task {
            await diskCache.store(entry, forKey: key)
            await updateDiskUsage()
        }
        
        // Limpiar caché si es necesario
        cleanupIfNeeded()
    }
    
    func retrieve<T: Codable>(_ type: T.Type, forKey key: String) async -> T? {
        totalRequests += 1
        
        // Buscar en memoria primero
        if let entry = memoryCache[key], !entry.isExpired {
            cacheHits += 1
            updateHitRate()
            return entry.data as? T
        }
        
        // Buscar en disco
        if let entry = await diskCache.retrieve(forKey: key), !entry.isExpired {
            cacheHits += 1
            updateHitRate()
            
            // Mover a memoria
            memoryCache[key] = entry
            updateMemoryUsage()
            
            return entry.data as? T
        }
        
        updateHitRate()
        return nil
    }
    
    func remove(forKey key: String) {
        memoryCache.removeValue(forKey: key)
        updateMemoryUsage()
        
        Task {
            await diskCache.remove(forKey: key)
            await updateDiskUsage()
        }
    }
    
    func clearAll() {
        memoryCache.removeAll()
        updateMemoryUsage()
        
        Task {
            await diskCache.clearAll()
            await updateDiskUsage()
        }
    }
    
    func clearExpired() {
        memoryCache = memoryCache.filter { !$0.value.isExpired }
        updateMemoryUsage()
        
        Task {
            await diskCache.clearExpired()
            await updateDiskUsage()
        }
    }
    
    // MARK: - Specific Cache Methods
    
    func cacheGolfCourses(_ courses: [GolfCourse]) {
        cache(courses, forKey: "golf_courses", expirationTime: 7200) // 2 horas
    }
    
    func retrieveGolfCourses() async -> [GolfCourse]? {
        return await retrieve([GolfCourse].self, forKey: "golf_courses")
    }
    
    func cacheGameModes(_ modes: [GameMode]) {
        cache(modes, forKey: "game_modes", expirationTime: 86400) // 24 horas
    }
    
    func retrieveGameModes() async -> [GameMode]? {
        return await retrieve([GameMode].self, forKey: "game_modes")
    }
    
    func cacheScoringTypes(_ types: [ScoringType]) {
        cache(types, forKey: "scoring_types", expirationTime: 86400) // 24 horas
    }
    
    func retrieveScoringTypes() async -> [ScoringType]? {
        return await retrieve([ScoringType].self, forKey: "scoring_types")
    }
    
    func cacheUserProfile(_ user: AppUser) {
        cache(user, forKey: "user_profile_\(user.id)", expirationTime: 1800) // 30 minutos
    }
    
    func retrieveUserProfile(userId: String) async -> AppUser? {
        return await retrieve(AppUser.self, forKey: "user_profile_\(userId)")
    }
    
    func cacheMatches<T: Codable>(_ matches: [T], type: String) {
        cache(matches, forKey: "matches_\(type)", expirationTime: 300) // 5 minutos
    }
    
    func retrieveMatches<T: Codable>(_ type: T.Type, matchType: String) async -> [T]? {
        return await retrieve([T].self, forKey: "matches_\(matchType)")
    }
    
    // MARK: - Private Methods
    
    private func estimateSize<T>(of object: T) -> Int {
        do {
            let data = try JSONEncoder().encode(AnyCodable(object))
            return data.count
        } catch {
            return 1024 // Tamaño por defecto
        }
    }
    
    private func updateMemoryUsage() {
        memoryUsage = Int64(memoryCache.values.reduce(0) { $0 + $1.size })
    }
    
    private func updateDiskUsage() async {
        diskUsage = await diskCache.getSize()
    }
    
    private func updateHitRate() {
        cacheHitRate = totalRequests > 0 ? Double(cacheHits) / Double(totalRequests) : 0.0
    }
    
    private func cleanupIfNeeded() {
        if memoryUsage > maxMemorySize {
            cleanupMemoryCache()
        }
    }
    
    private func cleanupMemoryCache() {
        // Remover entradas expiradas primero
        memoryCache = memoryCache.filter { !$0.value.isExpired }
        
        // Si aún es muy grande, remover las entradas más antiguas
        if memoryUsage > maxMemorySize {
            let sortedEntries = memoryCache.sorted { $0.value.timestamp < $1.value.timestamp }
            let entriesToRemove = sortedEntries.prefix(sortedEntries.count / 2)
            
            for entry in entriesToRemove {
                memoryCache.removeValue(forKey: entry.key)
            }
        }
        
        updateMemoryUsage()
    }
    
    private func startCleanupTimer() {
        Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { _ in // Cada 5 minutos
            Task { @MainActor in
                self.clearExpired()
            }
        }
    }
    
    private func loadCacheStatistics() {
        // Cargar estadísticas desde UserDefaults
        totalRequests = UserDefaults.standard.integer(forKey: "cache_total_requests")
        cacheHits = UserDefaults.standard.integer(forKey: "cache_hits")
        updateHitRate()
    }
    
    private func saveCacheStatistics() {
        UserDefaults.standard.set(totalRequests, forKey: "cache_total_requests")
        UserDefaults.standard.set(cacheHits, forKey: "cache_hits")
    }
}

// MARK: - Cache Entry

struct CacheEntry: Codable {
    let data: AnyCodable
    let timestamp: Date
    let expirationTime: TimeInterval
    let size: Int
    
    var isExpired: Bool {
        Date().timeIntervalSince(timestamp) > expirationTime
    }
}

// MARK: - AnyCodable

struct AnyCodable: Codable {
    let value: Any
    
    init<T>(_ value: T) {
        self.value = value
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if container.decodeNil() {
            value = NSNull()
        } else if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let string = try? container.decode(String.self) {
            value = string
        } else if let array = try? container.decode([AnyCodable].self) {
            value = array.map { $0.value }
        } else if let dictionary = try? container.decode([String: AnyCodable].self) {
            value = dictionary.mapValues { $0.value }
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "AnyCodable cannot decode value")
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch value {
        case is NSNull:
            try container.encodeNil()
        case let bool as Bool:
            try container.encode(bool)
        case let int as Int:
            try container.encode(int)
        case let double as Double:
            try container.encode(double)
        case let string as String:
            try container.encode(string)
        case let array as [Any]:
            try container.encode(array.map { AnyCodable($0) })
        case let dictionary as [String: Any]:
            try container.encode(dictionary.mapValues { AnyCodable($0) })
        default:
            throw EncodingError.invalidValue(value, EncodingError.Context(codingPath: container.codingPath, debugDescription: "AnyCodable cannot encode value"))
        }
    }
}

// MARK: - Disk Cache

actor DiskCache {
    private let fileManager = FileManager.default
    private let cacheDirectory: URL
    
    init() {
        let paths = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)
        cacheDirectory = paths[0].appendingPathComponent("HooligansGolfCache")
        
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }
    
    func store(_ entry: CacheEntry, forKey key: String) {
        let fileURL = cacheDirectory.appendingPathComponent(key)
        
        do {
            let data = try JSONEncoder().encode(entry)
            try data.write(to: fileURL)
        } catch {
            print("Error storing cache entry: \(error)")
        }
    }
    
    func retrieve(forKey key: String) -> CacheEntry? {
        let fileURL = cacheDirectory.appendingPathComponent(key)
        
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        
        do {
            let data = try Data(contentsOf: fileURL)
            return try JSONDecoder().decode(CacheEntry.self, from: data)
        } catch {
            print("Error retrieving cache entry: \(error)")
            return nil
        }
    }
    
    func remove(forKey key: String) {
        let fileURL = cacheDirectory.appendingPathComponent(key)
        try? fileManager.removeItem(at: fileURL)
    }
    
    func clearAll() {
        do {
            let contents = try fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil)
            for fileURL in contents {
                try fileManager.removeItem(at: fileURL)
            }
        } catch {
            print("Error clearing disk cache: \(error)")
        }
    }
    
    func clearExpired() {
        do {
            let contents = try fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil)
            for fileURL in contents {
                if let entry = retrieve(forKey: fileURL.lastPathComponent), entry.isExpired {
                    try fileManager.removeItem(at: fileURL)
                }
            }
        } catch {
            print("Error clearing expired cache entries: \(error)")
        }
    }
    
    func getSize() -> Int64 {
        do {
            let contents = try fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: [.fileSizeKey])
            return contents.reduce(0) { total, fileURL in
                let resourceValues = try? fileURL.resourceValues(forKeys: [.fileSizeKey])
                return total + Int64(resourceValues?.fileSize ?? 0)
            }
        } catch {
            return 0
        }
    }
}

// MARK: - Lazy Loading Extension

extension Array {
    func lazyChunked(into size: Int) -> [[Element]] {
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

// MARK: - Cache Statistics View

struct CacheStatisticsView: View {
    @StateObject private var cacheService = CacheService.shared
    
    var body: some View {
        Form {
            Section(header: Text("Estadísticas de Caché")) {
                HStack {
                    Text("Tasa de Aciertos")
                    Spacer()
                    Text("\(Int(cacheService.cacheHitRate * 100))%")
                        .foregroundColor(.green)
                }
                
                HStack {
                    Text("Total de Peticiones")
                    Spacer()
                    Text("\(cacheService.totalRequests)")
                }
                
                HStack {
                    Text("Aciertos de Caché")
                    Spacer()
                    Text("\(cacheService.cacheHits)")
                }
            }
            
            Section(header: Text("Uso de Memoria")) {
                HStack {
                    Text("Memoria")
                    Spacer()
                    Text(formatBytes(cacheService.memoryUsage))
                }
                
                HStack {
                    Text("Disco")
                    Spacer()
                    Text(formatBytes(cacheService.diskUsage))
                }
            }
            
            Section(header: Text("Acciones")) {
                Button("Limpiar Caché") {
                    cacheService.clearAll()
                }
                .foregroundColor(.red)
                
                Button("Limpiar Expirados") {
                    cacheService.clearExpired()
                }
                .foregroundColor(.orange)
            }
        }
        .navigationTitle("Estadísticas de Caché")
    }
    
    private func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useKB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}

#Preview {
    CacheStatisticsView()
} 