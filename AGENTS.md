# AGENTS.md

Guidelines for AI agents (Claude Code and others) working in this repository.

## What this is

**Helicon** — the showcase world for [Runek](https://github.com/nullorder/runek)
("shadcn for 3D worlds"): a walkable, editable, procedurally generated island built
entirely from Runek components. No binary assets, no server; deploys as a static site.

The whole scene is **data**: [`public/helicon.world.json`](./public/helicon.world.json)
(component nodes + world-level identity `meta`, `palette`, `fog`, `time`/`avatar`).
The app shell just loads that file and renders it via `<WorldRenderer>` (walk) or
`<WorldEditor>` (edit).

## Repository layout

```
index.html, vite.config.ts      Vite + React app shell
src/
  main.tsx, App.tsx, index.css  the app: load the world JSON, Walk/Edit toggle
  registry.ts                   name → component map for data-driven rendering
  runek/                        copy-first Runek component source (one file each)
public/helicon.world.json       the world itself — the main thing this repo grows
runek.config.json               runek CLI config (registry URL, install dir)
```

## Runek source (`src/runek/`)

`src/runek/` holds component source pulled from the Runek registry by the
`@runek/cli` CLI and owned by this repo, shadcn-style. The runtime is **not**
vendored: components import `@runek/core` from npm (a normal dependency), so
`src/runek/core/` no longer exists. Rules:

- **`just update` moves to a new Runek release**: every component and `@runek/core`
  together, via `npx @runek/cli update`. It merges in local edits and marks any
  conflicts. `runek.lock.json` records the release each component came from;
  commit it.
- **`just vendor` re-pulls everything with `--overwrite`** from the live registry
  (`runek.nullorder.org/r`) via `npx @runek/cli add` — local edits under
  `src/runek/` will be clobbered. Use `just vendor-local` to pull from a local
  `../runek` checkout when testing unreleased component changes. Prefer
  upstreaming component fixes to `nullorder/runek`, then re-vendor.
- `src/registry.ts` and `src/App.tsx` are owned here; when the upstream catalog
  changes, update `src/registry.ts` (and the `components` list in the `justfile`)
  to match.
- Don't bump `@runek/core` on its own: component source and core come from the
  same release, so use `just update`.

## Commands

This repo uses [`just`](https://just.systems) as the task runner.

```sh
just            # list all recipes
just install    # install dependencies (pnpm)
just dev        # Vite dev server
just build      # typecheck + production build
just preview    # preview the production build
just typecheck  # tsc --noEmit
just check      # the verification gate (typecheck + build)
just update     # move components and @runek/core to the newest Runek release
just vendor     # re-pull Runek component source from the live registry
just vendor-local  # re-pull from a local ../runek checkout (or a given path)
just clean      # remove build output + node_modules
```

Node ≥ 20 (Node 24 pinned via `.nvmrc`), pnpm. **Before handing off a change, run
`just check`** — it must pass.

## Growing the world

Edit `public/helicon.world.json`: a `nodes` list of `{ type, props }` plus `palette`
and `fog`. Use the in-app **✎ Edit** mode (click-select, gizmos, add/duplicate/
delete, ⌘Z undo) and **Export JSON** to round-trip changes back into the file. Keep
the world deterministic — placement and `seed`s live in data; the app code stays
free of randomness.

## Core principles (inherited from Runek — never compromise these)

1. **Procedural-first** — geometry from props + `seed`; no `.glb`, no textures, no CDN.
2. **A world is data** — every component is a pure, deterministic function of its props.
3. **Seeded determinism** — same seed → same result, everywhere.
4. **Parametric LOD** — detail scales with props/distance.
5. **Local-first** — no backend; the world deploys as a static site.

## Code conventions

- **TypeScript everywhere.** 1 unit = 1 meter, Y-up, rotations in radians.
- Match the vendored code's style (2-space indent, single quotes); avoid
  over-commenting — comment the *why*, not the *what*.

## Working agreements

- **Never run `git add` or `git commit` unless explicitly asked.** Leave staging
  and commits to the user.
