---
name: new-jpa-entity
description: Create a new JPA entity and its Spring Data repository. Use when asked to add a new persisted domain object or database table.
argument-hint: "[entity name and fields]"
---

Create the persisted entity described below, following the conventions in the `backend-conventions` skill (load it if not already in context).

Entity request: $ARGUMENTS

## Steps

1. **Design the table**: columns with correct types, nullability, and constraints (unique, foreign keys). Add an `id` (typically `Long`/`UUID` with `@GeneratedValue`), and `createdAt`/`updatedAt` audit columns only if the project already has that pattern elsewhere.
2. **Write the `@Entity` class** in `domain/` (or wherever existing entities live), with proper JPA annotations (`@Table`, `@Column`, `@ManyToOne`/`@OneToMany` etc. for relationships — use `FetchType.LAZY` for collections and to-one associations unless there's a specific reason not to).
3. **Write the repository**: `interface XRepository extends JpaRepository<X, Id>` plus any derived query methods actually needed.
4. **Write a repository test** using the project's existing integration-test setup (Testcontainers or in-memory DB — check what's already used, don't introduce a new approach).
5. **Verify**: run `mvn -q test -Dtest=<the new repository test>` and fix anything that fails.
6. **Report** the entity, its fields, and the files touched.
