import Foundation
import GRDB
import Logging

class StickerStore: ObservableObject {
    @Published var packs: [Pack] = []
    @Published var favorites: [Favorite] = []
    @Published var recents: [Recent] = []
    
    private let logger = Logger(label: "StickerStore")
    private let dbQueue: DatabaseQueue
    private let cacheDirectory: URL
    
    init() {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dbURL = documentsURL.appendingPathComponent("stickers.db")
        
        self.cacheDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("StickerBlast")
        
        do {
            try FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
            dbQueue = try DatabaseQueue(path: dbURL.path)
            try setupDatabase()
            loadData()
        } catch {
            logger.error("Failed to initialize database: \(error)")
            fatalError("Database initialization failed")
        }
    }
    
    private func setupDatabase() throws {
        try dbQueue.write { db in
            try db.execute(sql: """
                CREATE TABLE IF NOT EXISTS packs (
                    id TEXT PRIMARY KEY,
                    title TEXT NOT NULL,
                    short_name TEXT NOT NULL,
                    covers TEXT NOT NULL, -- JSON array
                    count INTEGER NOT NULL,
                    last_synced_at REAL NOT NULL,
                    is_animated BOOLEAN NOT NULL DEFAULT 0,
                    is_video BOOLEAN NOT NULL DEFAULT 0
                )
            """)
            
            try db.execute(sql: """
                CREATE TABLE IF NOT EXISTS stickers (
                    id TEXT PRIMARY KEY,
                    pack_id TEXT NOT NULL,
                    emoji TEXT NOT NULL,
                    tags TEXT NOT NULL, -- JSON array
                    type TEXT NOT NULL,
                    bytes_sha256 TEXT NOT NULL,
                    width INTEGER NOT NULL,
                    height INTEGER NOT NULL,
                    animation_meta TEXT, -- JSON or NULL
                    FOREIGN KEY (pack_id) REFERENCES packs(id)
                )
            """)
            
            try db.execute(sql: """
                CREATE TABLE IF NOT EXISTS assets (
                    id TEXT PRIMARY KEY,
                    sticker_id TEXT NOT NULL,
                    variant TEXT NOT NULL,
                    path TEXT NOT NULL,
                    size_bytes INTEGER NOT NULL,
                    width INTEGER NOT NULL,
                    height INTEGER NOT NULL,
                    created_at REAL NOT NULL,
                    FOREIGN KEY (sticker_id) REFERENCES stickers(id)
                )
            """)
            
            try db.execute(sql: """
                CREATE TABLE IF NOT EXISTS favorites (
                    id TEXT PRIMARY KEY,
                    sticker_id TEXT NOT NULL,
                    order_index INTEGER NOT NULL,
                    created_at REAL NOT NULL,
                    FOREIGN KEY (sticker_id) REFERENCES stickers(id)
                )
            """)
            
            try db.execute(sql: """
                CREATE TABLE IF NOT EXISTS recents (
                    id TEXT PRIMARY KEY,
                    sticker_id TEXT NOT NULL,
                    used_at REAL NOT NULL,
                    app_bundle_id TEXT,
                    FOREIGN KEY (sticker_id) REFERENCES stickers(id)
                )
            """)
            
            try db.execute(sql: """
                CREATE TABLE IF NOT EXISTS app_profiles (
                    id TEXT PRIMARY KEY,
                    bundle_id TEXT NOT NULL UNIQUE,
                    paste_method TEXT NOT NULL,
                    paste_delay_ms INTEGER NOT NULL,
                    animated_policy TEXT NOT NULL
                )
            """)
            
            try db.execute(sql: "CREATE INDEX IF NOT EXISTS idx_stickers_pack_id ON stickers(pack_id)")
            try db.execute(sql: "CREATE INDEX IF NOT EXISTS idx_assets_sticker_id ON assets(sticker_id)")
            try db.execute(sql: "CREATE INDEX IF NOT EXISTS idx_recents_used_at ON recents(used_at DESC)")
        }
    }
    
    private func loadData() {
        do {
            try dbQueue.read { db in
                self.packs = try Pack.fetchAll(db)
                self.favorites = try Favorite.fetchAll(db, sql: "SELECT * FROM favorites ORDER BY order_index")
                self.recents = try Recent.fetchAll(db, sql: "SELECT * FROM recents ORDER BY used_at DESC LIMIT 50")
            }
        } catch {
            logger.error("Failed to load data: \(error)")
        }
    }
    
    func savePack(_ pack: Pack) throws {
        try dbQueue.write { db in
            let coversJSON = try JSONEncoder().encode(pack.covers)
            let coversString = String(data: coversJSON, encoding: .utf8) ?? "[]"
            
            try db.execute(sql: """
                INSERT OR REPLACE INTO packs 
                (id, title, short_name, covers, count, last_synced_at, is_animated, is_video)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """, arguments: [pack.id, pack.title, pack.shortName, coversString, pack.count, pack.lastSyncedAt.timeIntervalSince1970, pack.isAnimated, pack.isVideo])
        }
        
        DispatchQueue.main.async {
            if let index = self.packs.firstIndex(where: { $0.id == pack.id }) {
                self.packs[index] = pack
            } else {
                self.packs.append(pack)
            }
        }
    }
    
    func saveSticker(_ sticker: Sticker) throws {
        try dbQueue.write { db in
            let tagsJSON = try JSONEncoder().encode(sticker.tags)
            let tagsString = String(data: tagsJSON, encoding: .utf8) ?? "[]"
            
            var animationMetaString: String?
            if let meta = sticker.animationMeta {
                let metaJSON = try JSONEncoder().encode(meta)
                animationMetaString = String(data: metaJSON, encoding: .utf8)
            }
            
            try db.execute(sql: """
                INSERT OR REPLACE INTO stickers 
                (id, pack_id, emoji, tags, type, bytes_sha256, width, height, animation_meta)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """, arguments: [sticker.id, sticker.packId, sticker.emoji, tagsString, sticker.type.rawValue, sticker.bytesSHA256, sticker.width, sticker.height, animationMetaString])
        }
    }
    
    func addToFavorites(_ stickerId: String) {
        do {
            let favorite = Favorite(stickerId: stickerId, order: favorites.count)
            
            try dbQueue.write { db in
                try db.execute(sql: """
                    INSERT OR REPLACE INTO favorites (id, sticker_id, order_index, created_at)
                    VALUES (?, ?, ?, ?)
                """, arguments: [favorite.id, favorite.stickerId, favorite.order, favorite.createdAt.timeIntervalSince1970])
            }
            
            DispatchQueue.main.async {
                self.favorites.append(favorite)
            }
        } catch {
            logger.error("Failed to add favorite: \(error)")
        }
    }
    
    func removeFromFavorites(_ stickerId: String) {
        do {
            try dbQueue.write { db in
                try db.execute(sql: "DELETE FROM favorites WHERE sticker_id = ?", arguments: [stickerId])
            }
            
            DispatchQueue.main.async {
                self.favorites.removeAll { $0.stickerId == stickerId }
            }
        } catch {
            logger.error("Failed to remove favorite: \(error)")
        }
    }
    
    func addToRecents(_ stickerId: String, appBundleId: String? = nil) {
        do {
            let recent = Recent(stickerId: stickerId, appBundleId: appBundleId)
            
            try dbQueue.write { db in
                // Remove any existing recent for this sticker
                try db.execute(sql: "DELETE FROM recents WHERE sticker_id = ?", arguments: [stickerId])
                
                // Add new recent
                try db.execute(sql: """
                    INSERT INTO recents (id, sticker_id, used_at, app_bundle_id)
                    VALUES (?, ?, ?, ?)
                """, arguments: [recent.id, recent.stickerId, recent.usedAt.timeIntervalSince1970, recent.appBundleId])
                
                // Keep only last 50 recents
                try db.execute(sql: """
                    DELETE FROM recents WHERE id NOT IN (
                        SELECT id FROM recents ORDER BY used_at DESC LIMIT 50
                    )
                """)
            }
            
            DispatchQueue.main.async {
                // Remove existing and add to front
                self.recents.removeAll { $0.stickerId == stickerId }
                self.recents.insert(recent, at: 0)
                
                // Keep only 50 in memory
                if self.recents.count > 50 {
                    self.recents = Array(self.recents.prefix(50))
                }
            }
        } catch {
            logger.error("Failed to add recent: \(error)")
        }
    }
    
    func getCacheDirectory() -> URL {
        return cacheDirectory
    }
}

// GRDB extensions for our models
extension Pack: FetchableRecord, PersistableRecord {
    static let databaseTableName = "packs"
    
    init(row: Row) throws {
        let coversString = row["covers"] as String
        let coversData = coversString.data(using: .utf8) ?? Data()
        let covers = try JSONDecoder().decode([String].self, from: coversData)
        
        self.init(
            id: row["id"],
            title: row["title"],
            shortName: row["short_name"],
            covers: covers,
            count: row["count"],
            lastSyncedAt: Date(timeIntervalSince1970: row["last_synced_at"]),
            isAnimated: row["is_animated"],
            isVideo: row["is_video"]
        )
    }
}

extension Favorite: FetchableRecord, PersistableRecord {
    static let databaseTableName = "favorites"
    
    init(row: Row) throws {
        self.init(
            stickerId: row["sticker_id"],
            order: row["order_index"]
        )
    }
}

extension Recent: FetchableRecord, PersistableRecord {
    static let databaseTableName = "recents"
    
    init(row: Row) throws {
        self.id = row["id"]
        self.stickerId = row["sticker_id"]
        self.usedAt = Date(timeIntervalSince1970: row["used_at"])
        self.appBundleId = row["app_bundle_id"]
    }
}