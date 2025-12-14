# Integración con Supabase

Este documento explica cómo integrar el SDK de Supabase en este proyecto para reemplazar las simulaciones actuales con conexiones reales a tu backend.

## Paso 1: Añadir Supabase SDK a través de Swift Package Manager

1. Abre el proyecto en Xcode
2. Selecciona "File" > "Add Packages..."
3. En el campo de búsqueda, pega la URL del repositorio de Supabase Swift: `https://github.com/supabase-community/supabase-swift.git`
4. Selecciona la última versión disponible (o la específica que desees usar)
5. Haz clic en "Add Package"
6. Selecciona los productos que necesitas (generalmente "Supabase" y "Auth")
7. Haz clic en "Add Package" para finalizar

## Paso 2: Configurar las credenciales de Supabase

Crea un archivo `Config.swift` en la carpeta `Services` con el siguiente contenido:

```swift
struct SupabaseConfig {
    static let apiURL = "https://TU-ID-PROYECTO.supabase.co"
    static let apiKey = "TU-API-KEY-ANON"
}
```

Reemplaza los valores con las credenciales de tu proyecto Supabase.

**Importante**: Asegúrate de añadir este archivo a .gitignore para no exponer tus credenciales en el repositorio.

## Paso 3: Implementar el SupabaseService

Actualiza el archivo `SupabaseService.swift` existente para utilizar el SDK real:

```swift
import Foundation
import Supabase
import Combine

class SupabaseService {
    static let shared = SupabaseService()
    
    private let client: SupabaseClient
    
    private init() {
        self.client = SupabaseClient(
            supabaseURL: URL(string: SupabaseConfig.apiURL)!,
            supabaseKey: SupabaseConfig.apiKey
        )
    }
    
    // A partir de aquí, implementa los métodos usando la API real de Supabase
    // ...
}
```

## Paso 4: Implementar las tablas en Supabase

Deberás crear las siguientes tablas en tu base de datos PostgreSQL de Supabase:

1. `users` - Información de los usuarios
2. `golf_courses` - Campos de golf
3. `tournaments` - Torneos
4. `tournament_participants` - Participantes de torneos
5. `quick_matches` - Partidos rápidos
6. `quick_match_players` - Jugadores de partidos rápidos

## Paso 5: Configurar Row Level Security (RLS)

Es importante configurar políticas de seguridad adecuadas para proteger tus datos:

```sql
-- Ejemplo para la tabla 'tournaments'
create policy "Tournaments are viewable by everyone" 
on tournaments for select using (true);

create policy "Users can insert their own tournaments" 
on tournaments for insert with check (auth.uid() = creator_id);

create policy "Users can update their own tournaments" 
on tournaments for update using (auth.uid() = creator_id);
```

## Paso 6: Actualizar el servicio para usar las APIs reales

Reemplaza las simulaciones con llamadas reales, por ejemplo:

```swift
func fetchTournaments() -> AnyPublisher<[Tournament], Error> {
    return Future<[Tournament], Error> { promise in
        Task {
            do {
                let response = try await self.client.database
                    .from("tournaments")
                    .select("*, golf_courses(*), tournament_participants(*)")
                    .execute()
                
                let tournaments: [Tournament] = try response.decode()
                promise(.success(tournaments))
            } catch {
                promise(.failure(error))
            }
        }
    }.eraseToAnyPublisher()
}
```

## Recursos adicionales

- [Documentación de Supabase Swift](https://supabase.com/docs/reference/swift/introduction)
- [Guía de autenticación de Supabase](https://supabase.com/docs/guides/auth)
- [Guía de base de datos de Supabase](https://supabase.com/docs/guides/database) 