# SKILL.md — EcoRide Technical Guide

## Architecture Decisions

### Why Spring Boot?
- Production-grade REST API with minimal boilerplate
- Spring Security + JWT for stateless authentication
- Spring Data JPA for type-safe MySQL queries
- Built-in Actuator for health monitoring

### Why Flutter?
- Single codebase for iOS + Android
- flutter_map (OpenStreetMap) — no API key required
- Provider for simple, predictable state management
- Native performance with Dart AOT compilation

### Why React + Vite?
- Fast HMR for admin dashboard development
- Recharts for analytics visualization
- Leaflet.js for fleet map view
- Tailwind CSS for rapid UI development

---

## Key Patterns Used

### Backend

#### JWT Flow
```
1. POST /api/auth/login → returns { token, refreshToken, user }
2. Client stores token in secure storage
3. All requests: Authorization: Bearer <token>
4. Token expires in 24h (configurable)
```

#### Repository Pattern
```java
// Always use interfaces extending JpaRepository
public interface ScooterRepository extends JpaRepository<Scooter, Long> {
    List<Scooter> findByStatus(ScooterStatus status);
    // Native query for geo-distance
    @Query(value = "SELECT * FROM scooters WHERE ...", nativeQuery = true)
    List<Scooter> findNearby(...);
}
```

#### DTO Pattern
- Never expose entities directly to API
- Use request/response DTOs with validation annotations
- MapStruct for entity↔DTO mapping

### Flutter

#### API Service Pattern
```dart
// Use Dio interceptors for automatic JWT injection
dio.interceptors.add(InterceptorsWrapper(
  onRequest: (options, handler) {
    final token = _storage.read('token');
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  },
));
```

#### State Management (Provider)
```dart
// One provider per feature domain
ChangeNotifierProvider(create: (_) => AuthProvider()),
ChangeNotifierProvider(create: (_) => ScooterProvider()),
ChangeNotifierProvider(create: (_) => RentalProvider()),
```

---

## MySQL Schema Notes

- Use `utf8mb4` charset for emoji support
- All timestamps in UTC (`TIMESTAMP` type)
- Soft deletes via `deleted_at` column
- Geo-coordinates stored as `DECIMAL(10,8)` / `DECIMAL(11,8)`
- Enum types for status fields

---

## Security Checklist

- [x] Passwords hashed with BCrypt (strength 12)
- [x] JWT signed with HS256 (256-bit secret minimum)
- [x] CORS configured for known origins only
- [x] Input validation on all DTOs (@Valid)
- [x] Admin endpoints protected by ROLE_ADMIN
- [x] SQL injection prevention via JPA parameterized queries
- [x] HTTPS recommended for production

---

## Environment Variables

Never commit secrets. Use `.env` files (excluded via `.gitignore`):

```bash
# backend/src/main/resources/application.properties
spring.datasource.password=${DB_PASSWORD}
jwt.secret=${JWT_SECRET}
```

---

## Common Commands

```bash
# Backend: run tests
cd backend && ./mvnw test

# Backend: build JAR
cd backend && ./mvnw clean package -DskipTests

# Admin: build for production
cd frontend-admin && npm run build

# Flutter: build APK
cd mobile && flutter build apk --release

# Flutter: analyze code
cd mobile && flutter analyze
```

---

## Troubleshooting

| Problem | Solution |
|---------|----------|
| CORS error from React | Check `CorsConfig.java` — add your dev origin |
| 401 on all requests | Token expired — re-login or check JWT secret |
| Flutter can't reach API | Use `10.0.2.2` for Android emulator, not `localhost` |
| MySQL connection refused | Check DB is running: `sudo service mysql start` |
| `flutter pub get` fails | Run `flutter clean` then retry |

