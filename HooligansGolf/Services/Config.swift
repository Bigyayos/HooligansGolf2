import Foundation

struct SupabaseConfig {
    static let apiURL = ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? "https://vjhgetlbhmzwnhqjvotr.supabase.co"
    static let apiKey = ProcessInfo.processInfo.environment["SUPABASE_KEY"] ?? "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZqaGdldGxiaG16d25ocWp2b3RyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDY0NTM5MzcsImV4cCI6MjA2MjAyOTkzN30.ZrZgUDvaUqJV1UulZRM8bizIjU4k8Uju7UWe9hfzXpA"
    
    // Configuración de buckets de almacenamiento
    static let storageBuckets = StorageBuckets(
        profiles: "profiles",
        courses: "courses",
        tournaments: "tournaments"
    )
}

struct StorageBuckets {
    let profiles: String
    let courses: String
    let tournaments: String
} 