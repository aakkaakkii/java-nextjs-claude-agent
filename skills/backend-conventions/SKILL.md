---
name: backend-conventions
description: Coding conventions and architecture for the Spring Boot / Maven Java backend — package layout, layering, DTOs, validation, error handling, and testing. Load automatically whenever writing or reviewing backend Java code.
---

## Layering

Controller → Service → Repository. Never call a `Repository` from a `Controller`, and never put business logic in a `Controller`.

- `controller/` — `@RestController` classes. Map HTTP to service calls. No business logic, no direct entity exposure.
- `service/` — `@Service` classes. Business logic and transaction boundaries (`@Transactional`).
- `repository/` — `interface XRepository extends JpaRepository<Entity, Id>`. No custom logic beyond query methods/`@Query`.
- `domain/` or `entity/` — JPA `@Entity` classes. Never returned directly from a controller.
- `dto/` — request/response records or classes. Controllers accept and return DTOs, not entities.
- `mapper/` — conversion between entity and DTO (MapStruct if already a dependency, otherwise plain static methods or constructors).
- `exception/` — custom exceptions plus a `@RestControllerAdvice` for centralized error handling.
- `config/` — `@Configuration` classes.

## DTOs and validation

- Request DTOs use `jakarta.validation` annotations (`@NotNull`, `@NotBlank`, `@Size`, etc.) and controller methods take `@Valid @RequestBody`.
- Prefer Java `record` for DTOs when the project's Java version supports it (check `pom.xml` `<java.version>` / `<maven.compiler.release>`).
- Response DTOs never leak JPA proxies, lazy collections, or internal-only fields (audit columns, password hashes, etc.).

## REST conventions

- Resource-oriented URLs: `/api/v1/orders`, `/api/v1/orders/{id}`, not verb-based paths.
- Standard status codes: `200` (read/update), `201` with `Location` header (create), `204` (delete), `400` (validation), `404` (not found), `409` (conflict), `422` only if the project already uses it elsewhere.
- Consistent error response shape across the whole API — check `exception/` for an existing `ErrorResponse`/`ProblemDetail` type before inventing a new one. Prefer Spring's built-in `ProblemDetail` (RFC 7807) if the project already targets Spring Boot 3+.
- Pagination: `Pageable` + `Page<T>` for list endpoints that can grow unbounded.

## Error handling

- Throw specific exceptions (`ResourceNotFoundException`, `ValidationException`, etc.) from the service layer.
- Map them to HTTP responses in one `@RestControllerAdvice`, not scattered `try/catch` in controllers.
- Never swallow exceptions silently; log at the point of handling, not at every call site.

## Dependency injection

- Constructor injection only. No field `@Autowired`. If Lombok is already a dependency, use `@RequiredArgsConstructor` on `final` fields.

## Testing

- Unit tests: JUnit 5 + Mockito, mock collaborators, one class under test per test class, named `XServiceTest`, `XControllerTest`.
- Controller slice tests: `@WebMvcTest` with `MockMvc`, mock the service layer.
- Repository/integration tests: `@DataJpaTest` or `@SpringBootTest` with Testcontainers if the project already uses Testcontainers (check `pom.xml`); otherwise an in-memory DB (H2) if that's the existing pattern. Don't introduce a new test infra approach without checking what the project already uses.
- Every new endpoint gets at least: one happy-path test, one validation-failure test, one not-found/error test.
- After writing code, run `mvn -q -DskipTests=false test -Dtest=<TestClass>` (or the full `mvn -q test` for smaller projects) to confirm it passes before considering the task done.

## Before adding a dependency

Check `pom.xml` first. Don't add a new library (MapStruct, Testcontainers, a new JSON lib, etc.) if the project doesn't already use it — ask or use what's there instead. If a dependency is genuinely needed, say so explicitly rather than silently editing `pom.xml`.
