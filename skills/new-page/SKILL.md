---
name: new-page
description: Scaffold a new Next.js page/route that calls the backend API, including loading and error states and a basic test. Use when asked to add a new frontend page, view, or route.
argument-hint: "[page description and route path]"
---

Implement the page described below, following the conventions in the `frontend-conventions` skill (load it if not already in context).

Page request: $ARGUMENTS

## Steps

1. **Locate the app structure.** Confirm whether the project uses the `app/` or `pages/` router, and find the right frontend package if this is a monorepo (look for `package.json` with a `next` dependency).
2. **Determine the route segment** and create `page.tsx` (plus `loading.tsx`/`error.tsx` if the page does async data fetching and the project uses that pattern elsewhere).
3. **Default to a Server Component.** Fetch data directly in the page/server component using the shared API client (`lib/api.ts` or equivalent) — don't invent a second way to call the backend if one already exists.
4. **Add interactivity as a client sub-component** only where actually needed (forms, buttons with handlers, local state) — keep it a small `"use client"` island, not the whole page.
5. **Handle loading and error states** explicitly: `loading.tsx` for the route, and inline handling for client-side fetches (e.g. failed form submission).
6. **Match TypeScript types** to the backend response shape (check `types/` for an existing type, or ask the `api-contract-reviewer` agent to verify against the actual backend DTO).
7. **Write a test**: a component test (Jest + React Testing Library) for the page or its interactive parts, matching the project's existing test pattern.
8. **Verify**: run the project's lint and typecheck (`npm run lint`, `npm run build` or `tsc --noEmit`) and the relevant test file. Fix anything that fails.
9. **Report** the route path, what it renders, and which backend endpoint(s) it calls.
