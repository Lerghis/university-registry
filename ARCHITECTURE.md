# Architecture & Design Notes

Short reference for how this project is structured as of tag `v0.4-rest-api`.

## 1. Layers

```
client -> web (controllers, DTOs, handler) -> service (business rules) -> repository -> MariaDB (Spring Data JPA and Hibernate)
```

| Package | Responsibility |
|---|---|
| `model` | Domain classes and JPA entities with self-validation |
| `exception` | Unchecked domain exception hierarchy (`RegistryException` subclasses) |
| `repository` | Spring Data JPA interfaces for queries and existence checks |
| `service` | Stateless business rules (existence, duplicates, safe deletes, averages) |
| `web` & `web.dto` | Thin controllers, request/response records and `GlobalExceptionHandler` |

Each layer talks only to the one directly below it, and constructor injection keeps dependencies one-way.

## 2. Key decisions

- **DTOs separate from entities:** DTOs validate request format with Bean Validation, while entities check domain rules (semester >= 1, grade from 0 to 10).
- **Consistent error responses:** `GlobalExceptionHandler` maps domain and validation errors to RFC 9457 `ProblemDetail` JSON (`400`, `404`, `409`, and generic `500` for unexpected database failures).
- **Schema validation on startup:** `ddl-auto=validate` checks entities against `docs/schema.sql` (`utf8mb4`, `ON DELETE RESTRICT` foreign keys and check constraints) instead of auto-modifying tables.
- **Composite keys and queries:** Link tables and grades use `@IdClass` (`StudentCourseId`, `ProfessorCourseId`). Simple lookups use derived methods; joins and averages use `@Query`.
- **Secrets kept out of git:** `db.properties` is git-ignored and imported with `spring.config.import`; only `db.properties.example` is committed.

## 3. What Spring replaced

| Written by hand in v0.3 | Spring version |
|---|---|
| `Main` building the object graph | Spring container and constructor injection |
| `DataSourceFactory` and JDBC DAOs | Spring Data JPA, Hibernate and HikariCP |
| Console menus and `try`/`catch` blocks | Controllers, DTOs and `@RestControllerAdvice` |

## 4. Known trade-offs

- Multi-step service methods (such as check then save) do not yet use `@Transactional`.
- List endpoints return all rows without pagination.
- Docker setup and Spring Security are planned next.