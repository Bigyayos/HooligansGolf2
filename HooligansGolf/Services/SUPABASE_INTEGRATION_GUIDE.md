# Guía de Integración con Supabase

Esta guía proporciona instrucciones detalladas para completar la integración de Supabase en la aplicación HooligansGolf, usando la API más reciente.

## Paso 1: Instalar el SDK de Supabase

1. Abre el proyecto en Xcode
2. Selecciona "File" > "Add Packages..."
3. En el campo de búsqueda, pega la URL del repositorio de Supabase Swift: `https://github.com/supabase-community/supabase-swift.git`
4. Selecciona la versión más reciente (o especifica la que desees usar)
5. Asegúrate de seleccionar los productos: `Supabase`, `Auth`, `Storage`, `Functions`, y `Realtime` (opcional)
6. Haz clic en "Add Package" para finalizar

## Paso 2: Configurar la Base de Datos en Supabase

1. Inicia sesión en tu proyecto de Supabase: https://app.supabase.io
2. Ve a la sección "SQL Editor"
3. Crea un nuevo script y copia el contenido de `DatabaseMigration.createTablesSQL`
4. Ejecuta el script para crear todas las tablas necesarias
5. Crea otro script con el contenido de `DatabaseMigration.securityPoliciesSQL`
6. Ejecuta el script para configurar las políticas de seguridad (RLS)
7. Crea un tercer script con el contenido de `DatabaseMigration.functionsAndTriggersSQL`
8. Ejecuta el script para crear funciones y disparadores

## Paso 3: Configuración de Autenticación

1. En el panel de Supabase, ve a "Authentication" > "Providers"
2. Habilita el proveedor "Email"
3. Configura la confirmación de correo según tus preferencias
4. En "Authentication" > "URL Configuration", asegúrate de que las URLs de redirección estén configuradas correctamente
5. Si deseas usar la autenticación social, configura los proveedores correspondientes

## Paso 4: Configuración de Almacenamiento

1. En el panel de Supabase, ve a "Storage"
2. Crea un nuevo bucket llamado "images"
3. Configura las políticas de acceso:
   - En la pestaña "Policies", añade una política para permitir a los usuarios autenticados subir imágenes
   - Configura una política pública para leer imágenes

## Paso 5: Uso de la API actualizada de Supabase

Hemos actualizado la implementación para usar correctamente la API de Supabase Swift. Algunos puntos importantes a tener en cuenta:

### Consultas a la base de datos

```swift
// Forma correcta de hacer consultas:
let query = client.database.from("tabla")
let response = try await query.select().execute()
let datos = try response.decoded()  // Usando nuestra extensión personalizada

// Inserciones:
try await query.insert(objeto).execute()

// Actualizaciones:
try await query.update(["campo": valor]).eq("id", value: id).execute()
```

### Autenticación

```swift
// Registro
let authResponse = try await client.auth.signUp(email: email, password: password)
let userId = authResponse.id

// Inicio de sesión
let authResponse = try await client.auth.signIn(email: email, password: password)
let userId = authResponse.session.user.id
```

### Almacenamiento

```swift
// Subida de archivos
let storage = client.storage
let bucket = storage.createBucket("images")
let uploadResponse = try await bucket.upload(
    path: "ruta/archivo.jpg",
    file: data,
    fileOptions: FileOptions(contentType: "image/jpeg")
)

// Obtener URL
let url = try await bucket.createSignedURL(path: "ruta/archivo.jpg", expiresIn: 3600)
```

## Paso 6: Migración de Datos (opcional)

Si ya tienes datos de prueba que quieres migrar a Supabase:

1. Considera crear un script de migración para insertar datos de muestra en la base de datos
2. O implementa una función que permita exportar datos de la aplicación e importarlos a Supabase

## Paso 7: Pruebas

Para verificar que la integración funciona correctamente:

1. Prueba el flujo de registro e inicio de sesión
2. Verifica que puedes crear y recuperar información de cada entidad:
   - Torneos
   - Campos de golf
   - Partidos rápidos
   - Perfiles de usuario
3. Prueba la subida de imágenes al almacenamiento

## Solución de problemas comunes

### Errores de API
Si encuentras errores relacionados con métodos o propiedades inexistentes, consulta la documentación más reciente de Supabase Swift, ya que la API puede haber cambiado.

### Problemas con tipos de datos
Asegúrate de que los tipos de datos en Swift coincidan con los de la base de datos. Utiliza las extensiones que hemos creado para manejar tipos específicos de PostgreSQL.

### Permisos insuficientes
Verifica las políticas RLS si obtienes errores de permisos. Asegúrate de que los usuarios tengan los permisos necesarios para realizar las operaciones que intentan.

## Consideraciones adicionales

### Manejo de errores
- Asegúrate de manejar adecuadamente los errores de red y de Supabase
- Implementa reintentos para operaciones importantes
- Muestra mensajes de error amigables para el usuario

### Caché y modo sin conexión
- Considera implementar un sistema de caché para mejorar el rendimiento
- Puedes usar Core Data para almacenar datos localmente cuando no hay conexión

### Seguridad
- Nunca almacenes la clave API de Supabase en texto plano en control de versiones
- Considera usar variables de entorno o configuración de compilación para diferentes entornos (desarrollo, pruebas, producción)

## Recursos útiles

- [Documentación oficial de Supabase Swift](https://supabase.com/docs/reference/swift/introduction)
- [Ejemplos de código de Supabase Swift](https://github.com/supabase-community/supabase-swift/tree/main/Examples)
- [Guía de autenticación de Supabase](https://supabase.com/docs/guides/auth)
- [Guía de almacenamiento de Supabase](https://supabase.com/docs/guides/storage)
- [Foro de la comunidad de Supabase](https://github.com/supabase/supabase/discussions) 