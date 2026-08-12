---
name: frontend-conventions
description: Coding conventions for the Next.js / TypeScript frontend — App Router structure, server vs client components, data fetching, calling the backend API, and testing. Load automatically whenever writing or reviewing frontend code.
---

## Project structure (App Router)

- `app/` — routes. A folder = a route segment; `page.tsx` renders it, `layout.tsx` wraps it, `loading.tsx` / `error.tsx` handle async and error states per segment.
- `components/` — shared, reusable UI components.
- `lib/` — non-UI logic: API client, utilities, types.
- `types/` — shared TypeScript types/interfaces, ideally mirroring backend DTOs.

Check whether the project uses the `app/` router or the legacy `pages/` router before scaffolding — follow whichever is already there.

## Server vs client components

- Default to Server Components. Only add `"use client"` when the component needs interactivity, state, effects, or browser-only APIs.
- Fetch data in Server Components (or Route Handlers) directly; don't wrap a Server Component's data fetch in a client-side `useEffect`.
- Keep client components small and push them to the leaves of the tree — a client "island" inside a server-rendered page, not the whole page.

## Calling the backend API

- Keep the backend base URL in one place (e.g. `lib/api.ts` or an env var like `NEXT_PUBLIC_API_URL` / a server-only `API_URL`), never hardcode `http://localhost:8080` inline in components.
- Server Components / Route Handlers can call the backend directly with `fetch` (no CORS concerns, can use a private, non-`NEXT_PUBLIC_` env var).
- Client Components calling the backend directly (not through a Route Handler) need the backend to allow CORS from the frontend origin — check the Spring Boot `CorsConfiguration` before assuming this works, or proxy through a Next.js Route Handler instead.
- Match backend field naming exactly. Spring Boot/Jackson defaults to camelCase JSON, same as TypeScript — don't add snake_case conversion unless the backend actually uses it.
- Model API responses with explicit TypeScript types/interfaces in `types/`, kept in sync with the backend DTOs (see the `api-contract-reviewer` agent for catching drift).

## Data fetching & state

- Prefer native `fetch` with Next.js caching/revalidation options for server-side data.
- For client-side data that needs caching, refetching, and loading/error states, use whatever the project already has (React Query/SWR) — don't introduce a new data-fetching library if one is already a dependency.
- Don't duplicate server state into client state unnecessarily; pass server-fetched data down as props where possible.

## Forms & validation

- Use the project's existing form library if there is one (react-hook-form, Formik, etc.); otherwise plain controlled inputs are fine for simple forms.
- Validate on the client for UX, but never trust it — the backend must validate independently.

## Styling

- Match whatever the project already uses (Tailwind, CSS Modules, styled-components, etc.) — check `package.json` and existing components before picking an approach.

## Testing

- Component tests: Jest + React Testing Library, colocated as `Component.test.tsx` or under `__tests__/`, matching the project's existing pattern.
- End-to-end/browser flows: Playwright, if the project already has it configured (or use the `browser-tester` agent to drive a running dev server manually).
- After writing code, run the project's lint/typecheck/test scripts from `package.json` (typically `npm run lint`, `npm run build` or `tsc --noEmit`, and `npm test`) before considering the task done.

## Before adding a dependency

Check `package.json` first. Don't add a new library (a data-fetching lib, a UI kit, a form lib, etc.) if the project doesn't already use it — ask or use what's there instead.
