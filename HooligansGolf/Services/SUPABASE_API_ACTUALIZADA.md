# Actualizaciones de la API de Supabase Swift

Este documento explica las correcciones adicionales realizadas en la implementación de Supabase para la aplicación HooligansGolf.

## Nuevas Correcciones

Después de revisar la documentación oficial de Supabase Swift, se han realizado las siguientes correcciones adicionales:

### 1. Estructura correcta para consultas a la base de datos

La API de Supabase Swift utiliza un patrón diferente al que habíamos implementado:

```swift
// Antes (incorrecto)
let query = client.database.from("users")
try await query.select().eq("id", value: id).limit(1).execute()

// Ahora (correcto)
let response = try await client.database
    .select()
    .table("users")
    .eq("id", value: id)
    .limit(1)
    .execute()
```

El método `from()` no existe en la API actual. En su lugar, se utiliza el método `table()` después de la operación que se desea realizar.

### 2. Acceso a la información del usuario en las respuestas de autenticación

```swift
// Antes (incorrecto)
let userId = authResponse.session.user.id

// Ahora (correcto)
if let userId = authResponse.user?.id {
    // ...
}
```

La propiedad `user` es opcional y debe ser desempaquetada con seguridad.

### 3. Manejo de buckets en Storage

```swift
// Antes (incorrecto)
let bucket = storage.createBucket("images")

// Ahora (correcto)
let bucket = client.storage.bucket(id: "images")
```

No se utiliza `createBucket` para acceder a un bucket existente, sino el método `bucket(id:)`.

## Estructura API Correcta de Supabase Swift

### Autenticación

```swift
// Registro
let authResponse = try await client.auth.signUp(
    email: email,
    password: password,
    data: metadata
)
let userId = authResponse.user?.id

// Inicio de sesión
let authResponse = try await client.auth.signIn(
    email: email,
    password: password
)
let userId = authResponse.user?.id

// Cierre de sesión
try await client.auth.signOut()
```

### Operaciones de Base de Datos

```swift
// Consulta
let response = try await client.database
    .select("campo1, campo2, relacion(*)")
    .table("tabla")
    .eq("campo", value: valor)
    .limit(1)
    .execute()

// Inserción
try await client.database
    .insert(objeto)
    .table("tabla")
    .execute()

// Actualización
try await client.database
    .update(["campo": valor])
    .table("tabla")
    .eq("id", value: id)
    .execute()

// Eliminación
try await client.database
    .delete()
    .table("tabla")
    .eq("id", value: id)
    .execute()
```

### Almacenamiento

```swift
// Obtener referencia a un bucket
let bucket = client.storage.bucket(id: "nombre_bucket")

// Subir archivo
let uploadResponse = try await bucket.upload(
    path: "ruta/archivo.jpg",
    file: data,
    fileOptions: .init(contentType: "image/jpeg")
)

// Obtener URL firmada
let url = try await bucket.createSignedURL(path: "ruta/archivo.jpg", expiresIn: 3600)
```

## Conclusión

Las correcciones realizadas alinean nuestro código con la API oficial de Supabase Swift, lo que debería resolver los errores y permitir una integración correcta con el servicio de Supabase. 