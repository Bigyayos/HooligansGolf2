# HOOLIGANS GOLF - PROMPT PARA IA

## DESCRIPCIÓN DE LA APLICACIÓN

**HooligansGolf** es una aplicación iOS nativa desarrollada en **SwiftUI** para la gestión y seguimiento de partidos, torneos y campos de golf. La aplicación permite a los usuarios crear y participar en partidos rápidos, organizar torneos, acceder a información de campos de golf y llevar registro de hándicaps y puntuaciones.

### Propósito
Facilitar la organización y gestión de partidos de golf, permitiendo a los usuarios:
- Crear partidos rápidos con diferentes modos de juego
- Organizar y participar en torneos
- Gestionar puntuaciones en tiempo real
- Consultar información de campos de golf
- Llevar registro de hándicaps y estadísticas personales

---

## ARQUITECTURA Y TECNOLOGÍAS

### Stack Tecnológico
- **Lenguaje**: Swift 5.9+
- **Framework UI**: SwiftUI
- **Backend**: Supabase (PostgreSQL + Auth)
- **Arquitectura**: MVVM (Model-View-ViewModel)
- **Gestión de Estado**: Combine + @StateObject/@EnvironmentObject
- **Tests**: XCTest

### Estructura del Proyecto
```
HooligansGolf/
├── Models/              # Modelos de datos
├── ViewModels/          # Lógica de negocio
├── Views/              # Interfaces de usuario
├── Services/           # Servicios (API, Supabase, etc.)
├── Utils/              # Utilidades y constantes
└── Assets/             # Recursos (imágenes, colores)
```

---

## MODELOS DE DATOS PRINCIPALES

### 1. AppUser
Representa un usuario de la aplicación con información completa del perfil.

**Propiedades clave**:
- `id`: Identificador único (UUID de Supabase)
- `email`: Correo electrónico
- `name`: Nombre del usuario
- `handicap`: Hándicap del golfista (opcional)
- `location`: Ubicación del usuario
- `gender`: Género (Masculino/Femenino)
- `tournamentsPlayed`: Contador de torneos jugados
- `quickMatchesPlayed`: Contador de partidos rápidos
- Campos de autenticación de Supabase Auth

### 2. Tournament
Representa un torneo de golf con participantes y grupos.

**Propiedades clave**:
- `id`: Identificador único
- `name`: Nombre del torneo
- `courseId`: ID del campo de golf
- `course`: Objeto GolfCourse (relación)
- `date`: Fecha del torneo
- `format`: Formato (medal_play, stableford, match_play)
- `status`: Estado (upcoming, in_progress, completed, cancelled)
- `participants`: Array de Participant
- `groups`: Array de Group

**Tipos anidados**:
- `Participant`: Representa un participante con handicap, género, tee color, puntuaciones y posición final
- `Group`: Representa un grupo de participantes en el torneo

### 3. IndividualMatch / QuickMatch
Representa un partido rápido individual o partido en general.

**Propiedades clave**:
- `id`: Identificador único
- `courseId`: ID del campo
- `date`: Fecha del partido
- `status`: Estado (scheduled, pending, in_progress, completed, cancelled)
- `scoringTypeId`: ID del tipo de puntuación
- `gameModeId`: ID del modo de juego
- `format`: Formato del partido
- `location`: Ubicación

**Tipos anidados**:
- `Player`: Representa un jugador con handicap, género, tee color, puntuaciones (scores, stableford_points, net_scores)

### 4. GolfCourse
Representa un campo de golf.

**Propiedades clave**:
- `id`: Identificador único
- `name`: Nombre del campo
- `location`: Ubicación
- `holes`: Número de hoyos (18, 9)
- `par`: Par del campo
- `rating`: Rating del campo
- `slope`: Slope rating
- `tees`: Array de información de tees

### 5. GameTypes
Define los tipos de juegos y modos disponibles.

**Enums importantes**:
- `Gender`: Masculino/Femenino
- `GameModeType`: individual, fourball, foursome, greensome, greensomeChapman, scramble
- `MatchStatus`: Estados de partido
- `TournamentStatus`: Estados de torneo
- `ScoringType`: Tipos de puntuación (Stableford, Against Par, etc.)

**Structs**:
- `GameMode`: Define un modo de juego con número mínimo y máximo de jugadores
- `HandicapRules`: Reglas para cálculo de hándicap
- `ScoreCalculation`: Funciones para calcular puntuaciones Stableford y Against Par

---

## SERVICIOS

### 1. SupabaseService
Servicio principal para comunicación con el backend Supabase.

**Responsabilidades**:
- Autenticación de usuarios (sign in, sign up, sign out)
- CRUD de torneos
- CRUD de partidos rápidos
- CRUD de campos de golf
- Fetch de modos de juego
- Fetch de tipos de puntuación
- Gestión de participantes y jugadores
- Operaciones con JSONB para puntuaciones

**Métodos principales**:
- `authenticate(email:password:)` → AppUser
- `fetchTournaments()` → [Tournament]
- `createTournament(_:)` → Tournament
- `fetchQuickMatches()` → [QuickMatch]
- `createQuickMatch(_:)` → QuickMatch
- `fetchGolfCourses()` → [GolfCourse]
- `fetchGameModes()` → [GameMode]
- `fetchScoringTypes()` → [ScoringType]

### 2. AuthViewModel
Gestiona el estado de autenticación de la aplicación.

**Propiedades**:
- `isAuthenticated`: Bool
- `currentUser`: AppUser?
- `error`: IdentifiableError?

**Funciones principales**:
- `signIn(email:password:)`
- `signUp(email:password:name:)`
- `signOut()`
- `loadCurrentUser()`

### 3. ScoringService
Maneja la lógica de puntuación y cálculo de hándicaps.

**Responsabilidades**:
- Calcular puntuaciones Stableford
- Calcular puntuaciones contra par
- Calcular hándicap de equipo según modo de juego
- Calcular puntuaciones netas

### 4. LiveScoringService
Gestiona la puntuación en tiempo real durante un partido.

**Funciones**:
- `startScoring(matchId:)`
- `updateScore(playerId:hole:strokes:)`
- `calculateTotals()`

---

## VIEWMODELS

### AuthViewModel
Gestiona autenticación y perfil de usuario.

### TournamentViewModel
Gestiona torneos (listado, creación, edición, eliminación).

### MatchViewModel / QuickMatchViewModel
Gestiona partidos rápidos (creación, puntuación en tiempo real, resultados).

### GolfCourseViewModel
Gestiona campos de golf (búsqueda, selección, información detallada).

### GameConfigurationViewModel
Gestiona configuración de juegos (modos, tipos de puntuación).

### SettingsViewModel
Gestiona configuración de la aplicación.

### SecurityViewModel
Gestiona seguridad y privacidad.

---

## VISTAS PRINCIPALES

### ContentView
Pantalla de inicio que muestra logo y características. Redirige a autenticación o a MainTabView.

### MainTabView
Contenedor principal con tabs:
- Inicio
- Partidos
- Torneos
- Campos
- Perfil

### AuthView
Pantalla de autenticación (sign in / sign up).

### CreateMatchView
Vista para crear un nuevo partido rápido.

### MatchesView
Lista de partidos del usuario.

### Views/Tournaments/
- `TournamentsListView`: Lista de torneos
- `TournamentDetailView`: Detalle de un torneo
- `CreateTournamentView`: Crear torneo

### Views/QuickMatches/
Múltiples vistas para gestión de partidos rápidos:
- Lista de partidos
- Creación de partido
- Puntuación en tiempo real
- Resultados

### Views/GolfCourses/
- Lista de campos
- Detalle de campo

### Views/Profile/
- Perfil de usuario
- Editar perfil
- Estadísticas
- Ajustes

---

## FLUJO DE USUARIO TÍPICO

1. **Registro/Login**: Usuario se autentica con email y contraseña
2. **Navegación**: Accede a la pestaña de "Partidos" o "Torneos"
3. **Creación**: Puede crear un nuevo partido o torneo
4. **Selección de Campo**: Elige un campo de golf de la lista
5. **Configuración**: Selecciona modo de juego, tipo de puntuación, hándicaps
6. **Inicio del Partido**: Comienza el partido con estado "in_progress"
7. **Puntuación**: Registra golpes por hoyo en tiempo real
8. **Finalización**: El partido se completa con cálculo automático de resultados
9. **Historial**: Los resultados quedan guardados en el perfil del usuario

---

## CARACTERÍSTICAS TÉCNICAS

### Gestión de Datos JSONB
Los puntuaciones se almacenan como JSONB en Supabase:
```swift
scores: [String: Int]        // "hole_1": 4
stablefordPoints: [String: Int]
netScores: [String: Int]
```

### Cálculo de Hándicap por Modo
- **Individual**: Hándicap del jugador
- **Fourball**: Promedio de hándicaps
- **Foursome**: Promedio de hándicaps
- **Greensome**: Promedio de hándicaps
- **Scramble**: Promedio de hándicaps

### Sistemas de Puntuación
- **Stableford**: 
  - -3 o mejor = 5 puntos
  - -2 (Eagle) = 4 puntos
  - -1 (Birdie) = 3 puntos
  - 0 (Par) = 2 puntos
  - +1 (Bogey) = 1 punto
  - +2 o peor = 0 puntos

- **Against Par**:
  - Bajo par = +1
  - Par = 0
  - Sobre par = -1

### Estados de Partidos/Torneos
- `scheduled`: Programado
- `pending`: Pendiente
- `in_progress`: En curso
- `completed`: Completado
- `cancelled`: Cancelado

---

## INTEGRACIÓN CON SUPABASE

### Tablas Principales
- `users`: Usuarios (manejado por Supabase Auth)
- `golf_courses`: Campos de golf
- `tournaments`: Torneos
- `tournament_participants`: Participantes de torneos
- `tournament_groups`: Grupos de torneos
- `quick_matches`: Partidos rápidos
- `quick_match_players`: Jugadores de partidos
- `game_modes`: Modos de juego
- `scoring_types`: Tipos de puntuación

### Row Level Security (RLS)
- Políticas de seguridad configuradas para proteger datos
- Usuarios solo pueden ver/modificar sus propios datos
- Algunos datos son públicos (campos de golf)

---

## CONFIGURACIÓN DE COLORES

La aplicación utiliza colores personalizados relacionados con el golf:
- **Verde primario**: `#2D5A27`
- **Verde secundario**: `#8B9F69`
- **Fondo gradiente**: De verde oscuro a verde claro

---

## CASOS DE USO IMPORTANTES

1. **Usuario crea un partido rápido**: 
   - Selecciona campo, modo de juego, añade jugadores con hándicaps
   - Inicia el partido y registra puntuaciones
   - Al finalizar, se calculan automáticamente los resultados

2. **Usuario participa en un torneo**:
   - Se une a un torneo existente
   - Se le asigna a un grupo
   - Juega su ronda y registra su puntuación
   - Ve clasificación actualizada

3. **Usuario busca un campo**:
   - Busca por nombre o ubicación
   - Ve información detallada (holes, par, rating, slope, tees)

4. **Usuario gestiona su perfil**:
   - Actualiza hándicap
   - Ve estadísticas (partidos jugados, torneos)
   - Revisa historial

---

## NOTAS PARA DESARROLLO

- Todos los ViewModels utilizan Combine para gestión reactiva de estado
- Los datos se cachean localmente cuando es posible
- Las puntuaciones se validan antes de guardar
- Los cálculos de hándicap se realizan automáticamente según el modo de juego
- La aplicación soporta tanto modo online como offline (con cache)
- Los errores se muestran al usuario de forma amigable usando IdentifiableError

---

## REQUISITOS DE SISTEMA

- iOS 15.0+
- Xcode 14.0+
- Swift 5.9+
- Conexión a internet para sincronización con Supabase
- Cuenta de Supabase para backend

---

## FUTURAS MEJORAS

- Notificaciones push para nuevos torneos/partidos
- Funcionalidad social (seguir amigos, compartir resultados)
- Análisis estadístico avanzado
- Integración con wearables (Apple Watch)
- Modo offline completo con sync posterior
- Sistema de logros y badges

