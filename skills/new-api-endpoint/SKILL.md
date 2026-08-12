---
name: new-api-endpoint
description: Scaffold a complete new REST API endpoint in the Spring Boot backend, from controller through tests. Use when asked to add a new backend endpoint, resource, or route.
argument-hint: "[resource/endpoint description, e.g. 'GET /api/v1/orders/{id}']"
---

Implement the endpoint described below, following the conventions in the `backend-conventions` skill (load it if not already in context).

Endpoint request: $ARGUMENTS

## Steps

1. **Locate the module.** Find the existing package structure (`controller/`, `service/`, `repository/`, `dto/`, `domain/`) — if this is a multi-module or monorepo project, find the right backend module first (look for `pom.xml`).
2. **Design the contract** before writing code: HTTP method, path, request DTO fields (with validation), response DTO fields, status codes for success and each error case.
3. **Implement bottom-up**: repository query (if new) → service method (business logic, transaction boundary) → controller method (HTTP mapping only) → DTOs → mapper (entity ↔ DTO).
4. **Wire error handling** through the existing `@RestControllerAdvice` — add a new exception type only if an equivalent doesn't already exist.
5. **Write tests**: a `@WebMvcTest` (or equivalent) controller test covering the happy path, a validation failure, and an error case; a service unit test if there's non-trivial logic; a repository test if a new query method was added.
6. **Verify**: run `mvn -q test -Dtest=<the new test classes>` and fix any failures. Then run a broader `mvn -q compile` to make sure nothing else broke.
7. **Report** the endpoint's method, path, request/response shape, and file paths touched, so the frontend side can be implemented against it (use `new-page` or the `full-stack-feature` skill for that).
