# Helicon — the Runek showcase world. Run `just` (or `just --list`) to see all recipes.

# Every renderable component in the Runek registry. `@runek/core` is an npm
# dependency (package.json), not vendored — components import it directly.
components := "player terrain room house wall floor roof door window staircase table chair clock sign lamp rug shelf bookshelf lake shore fountain rocks sky clouds grass trees bush flowers hedge lightrig fence bridge arch pillar well path bench bed crate barrel plant campfire birds sailboat cliff ocean road slab curvedwall palm pool person portal compass hut stool tent counter signpost book ceilinglight chandelier desklamp picturelight flag windmill dock desk monitor sofa officechair tv screen poster whiteboard fridge coffeemachine arcadecabinet pooltable tabletennis chessboard gameconsole tableware tikitorch interactable rift ship neon-strip lighthouse cave glass-wall kitchen-units piano drum-kit guitar diffuser beach-chair umbrella newspapers magazine-rack glass-rail mic-stand speaker acoustic-panel bass-trap ladder ac-unit awning blade-sign cable-sag pipe-run roller-shutter vent vending-machine tower street-lamp neon-sign billboard hologram wet-street rain steam-vent glow-sky skyline crowd flying-traffic coffee-gear"

# List available recipes
default:
    @just --list

# Install dependencies
install:
    pnpm install

# Run the dev server
dev:
    pnpm dev

# Type-check then build for production
build:
    pnpm build

# Preview the production build
preview:
    pnpm preview

# Type-check only
typecheck:
    pnpm typecheck

# Full verification gate: typecheck + build
check: build

# Move every component and `@runek/core` to the newest release together, merging in
# local edits (`npx @runek/cli diff --core latest` previews it).
update:
    npx @runek/cli@latest update --core latest

# Re-pull Runek component source into src/runek from the live registry,
# overwriting local copies. Components import `@runek/core` (the npm package),
# so imports are kept verbatim and core is never vendored.
vendor:
    npx @runek/cli@latest add --overwrite --no-install {{components}}

# Same, but from a local runek checkout — for testing unreleased component changes.
vendor-local RUNEK="../runek":
    node {{RUNEK}}/packages/cli/src/index.ts add --overwrite --no-install \
        --registry {{RUNEK}}/registry {{components}}

# Remove build output and installed dependencies
clean:
    rm -rf node_modules dist .vite
