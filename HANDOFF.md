# 🚀 FINIA APP — HANDOFF COMPLETO
> Fecha: Junio 2026 | Continuar desarrollo desde aquí

---

## 📋 RESUMEN DEL PROYECTO

App financiera para LATAM con IA. Stack: Flutter (frontend) + NestJS (backend).
Actualmente corre en simulador iPhone 17 con datos mockeados.

---

## 📁 ESTRUCTURA

```
/Users/sergiosteven/Desktop/finia/
├── finia-api/          ← Backend NestJS (puerto 3000)
├── finia_app/          ← Frontend Flutter
└── HANDOFF.md          ← Este archivo
```

---

## 🔧 CÓMO CORRER

### Backend:
```bash
# Asegurarse que Docker esté corriendo (PostgreSQL + Redis)
docker ps

# Iniciar backend
cd /Users/sergiosteven/Desktop/finia/finia-api
npm run start:dev
```

### Frontend iOS Simulator:
```bash
open -a Simulator
cd /Users/sergiosteven/Desktop/finia/finia_app
flutter run -d A02C180B-F246-4B55-8947-38EF22061A6A
```

### Frontend macOS:
```bash
cd /Users/sergiosteven/Desktop/finia/finia_app
flutter run -d macos
open build/macos/Build/Products/Debug/finia_app.app
```

---

## ✅ BACKEND COMPLETADO (NestJS)

### Módulos implementados:
| Módulo | Endpoints |
|--------|-----------|
| Auth | POST /auth/register, /auth/login, /auth/refresh, /auth/logout |
| Transactions | GET/POST/PATCH/DELETE /transactions + GET /transactions/summary/:month |
| Accounts | CRUD /accounts |
| Categories | CRUD /categories |
| Budgets | CRUD /budgets + GET /budgets/summary |
| Goals | CRUD /goals + PATCH /goals/:id/add-funds |
| AI | POST /ai/analyze, POST /ai/categorize, GET /ai/tip |

### Entities:
- UserEntity, AccountEntity, CategoryEntity
- TransactionEntity, BudgetEntity, GoalEntity

### Archivo .env:
```env
NODE_ENV=development
PORT=3000
DB_HOST=localhost
DB_PORT=5432
DB_USER=finia
DB_PASSWORD=finia_secret
DB_NAME=finia_db
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=
JWT_SECRET=finia_super_secret_jwt_key_minimum_32_characters_here
JWT_EXPIRES_IN=15m
GOOGLE_CLIENT_ID=placeholder
GOOGLE_CLIENT_SECRET=placeholder
GOOGLE_CALLBACK_URL=http://localhost:3000/api/v1/auth/google/callback
OPENAI_API_KEY=placeholder
ANTHROPIC_API_KEY=placeholder   ← REEMPLAZAR CON KEY REAL
CORS_ORIGINS=http://localhost:3000
```

### Fix importante en auth.service.ts (buildTokens):
```typescript
// Todos los campos tienen ?? para evitar null
user: {
  id: user.id ?? '',
  email: user.email ?? '',
  fullName: user.fullName ?? '',
  avatarUrl: user.avatarUrl ?? '',
  subscriptionPlan: user.subscriptionPlan ?? 'free',
  defaultCurrency: user.defaultCurrency ?? 'COP',
  locale: user.locale ?? 'es-CO',
}
```

---

## ✅ FRONTEND COMPLETADO (Flutter)

### Pantallas implementadas:
| Pantalla | Archivo | Estado |
|----------|---------|--------|
| Login | lib/features/auth/presentation/screens/login_screen.dart | ✅ |
| Registro | lib/features/auth/presentation/screens/register_screen.dart | ✅ |
| Dashboard | lib/features/dashboard/presentation/screens/dashboard_screen.dart | ✅ Gráfica barras |
| Transacciones | lib/features/transactions/presentation/screens/transactions_screen.dart | ✅ Filtros |
| Agregar TX | lib/features/transactions/presentation/screens/add_transaction_screen.dart | ✅ Teclado num |
| Presupuesto | lib/features/budgets/presentation/screens/budgets_screen.dart | ✅ Dona chart |
| Metas | lib/features/goals/presentation/screens/goals_screen.dart | ✅ Barras chart |
| IA Chat | lib/features/ai/presentation/screens/ai_screen.dart | ✅ Chat simulado |
| Perfil | lib/features/profile/presentation/screens/profile_screen.dart | ✅ |

### Core:
```
lib/core/
├── constants/app_constants.dart    ← baseUrl configurada
├── theme/app_theme.dart            ← Dark theme completo
├── network/api_client.dart         ← Dio + JWT interceptor
├── storage/secure_storage.dart     ← FlutterSecureStorage
└── router/app_router.dart          ← GoRouter
```

### Design System (AppColors):
```dart
background   = Color(0xFF0F172A)   // Fondo oscuro
surface      = Color(0xFF1E293B)   // Cards
surfaceLight = Color(0xFF334155)   // Cards secundarias
primary      = Color(0xFF6366F1)   // Morado principal
primaryDark  = Color(0xFF4F46E5)   // Morado oscuro
secondary    = Color(0xFF10B981)   // Verde
danger       = Color(0xFFEF4444)   // Rojo
warning      = Color(0xFFF59E0B)   // Amarillo
income       = Color(0xFF10B981)   // Verde ingresos
expense      = Color(0xFFEF4444)   // Rojo gastos
textPrimary  = Color(0xFFF8FAFC)   // Texto principal
textSecondary= Color(0xFF94A3B8)   // Texto secundario
divider      = Color(0xFF2D3748)   // Divisores
```

### pubspec.yaml (dependencias clave):
```yaml
flutter_riverpod: ^2.6.1
go_router: ^14.6.2
dio: ^5.7.0
flutter_secure_storage: ^9.2.2
fl_chart: ^1.2.0
intl: ^0.20.2
google_fonts: ^6.2.1
shimmer: ^3.0.0
lottie: ^3.1.3
shared_preferences: ^2.3.3
```

---

## ⚠️ ISSUES CONOCIDOS

### 1. Login/Registro no funciona completamente
- El redirect del router está DESACTIVADO temporalmente (`return null` en app_router.dart)
- Para activarlo cuando funcione el auth:
```dart
// En app_router.dart, cambiar redirect a:
redirect: (context, state) async {
  final loggedIn = await SecureStorage.isLoggedIn();
  final isAuth = state.matchedLocation.startsWith('/auth');
  if (!loggedIn && !isAuth) return '/auth/login';
  if (loggedIn && isAuth) return '/dashboard';
  return null;
},
```

### 2. IP del backend para iOS
- En `lib/core/constants/app_constants.dart` está hardcodeada la IP:
```dart
static const String baseUrl = 'http://192.168.10.6:3000/api/v1';
```
- Si cambia la IP del Mac: `ipconfig getifaddr en0`

### 3. Datos mockeados
- TODAS las pantallas usan datos de ejemplo hardcodeados
- Conectar al backend real cuando el auth funcione
- Los providers de Riverpod están en cada feature/domain/

### 4. transactions_repository.dart
- Tiene sintaxis `?type` (null-aware spread) — verificar compatibilidad
- Si da error, cambiar a: `if (type != null) 'type': type`

### 5. flutter_secure_storage
- No soporta Swift Package Manager aún (warning en build)
- No es error crítico, solo warning

---

## 🔜 PENDIENTE POR CONSTRUIR

### Alta prioridad:
1. **Fix auth completo** — que login/registro funcione end-to-end
2. **Conectar datos reales** — quitar todos los mocks
3. **Pantalla Cuentas** — ver saldos de cuentas bancarias
4. **IA real** — conectar AiScreen al endpoint `/ai/analyze`

### Media prioridad:
5. **Onboarding** — pantallas de bienvenida (3-4 slides)
6. **Gráfica línea** — evolución mensual en dashboard
7. **Búsqueda** en transacciones (el botón ya existe)
8. **Filtros** por fecha y categoría en transacciones

### Baja prioridad:
9. **Notificaciones push**
10. **Auth Google OAuth**
11. **Modo premium** — paywall
12. **Exportar PDF** de reportes
13. **Widget iOS** — resumen en pantalla inicio

---

## 🐳 INFRAESTRUCTURA LOCAL (Docker)

```bash
# Ver que estén corriendo:
docker ps

# Si no están corriendo, buscar docker-compose.yml en:
# /Users/sergiosteven/Desktop/finia/finia-api/docker-compose.yml
docker-compose up -d
```

Servicios:
- PostgreSQL 16 → puerto 5432
- Redis 7 → puerto 6379

---

## 📱 SIMULADOR

- **Dispositivo:** iPhone 17
- **ID:** A02C180B-F246-4B55-8947-38EF22061A6A
- **Abrir simulador:** `open -a Simulator`

---

## 🎯 CÓMO CONTINUAR EN NUEVA VENTANA

Pega este mensaje al inicio:

```
Estoy desarrollando Finia, una app financiera para LATAM con Flutter + NestJS.
El proyecto está en /Users/sergiosteven/Desktop/finia/
Lee el archivo HANDOFF.md en esa carpeta para el contexto completo.
Quiero continuar con: [LO QUE QUIERAS HACER]
```

---

*Generado automáticamente — Finia App v0.1.0*
