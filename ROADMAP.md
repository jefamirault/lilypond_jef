# Roadmap

Ordered so each step builds on the last. The Docker image (step 2) is shared
infrastructure: CI uses it to validate examples, and the server uses it as the
compile sandbox.

1. **API contract** — spec the compile endpoint: request/response formats,
   error shapes, limits, auth. See `docs/api-contract.md`.
2. **Docker image, LilyPond 2.22.1 pinned** — matches the local version so CI
   failures mean real regressions, not syntax drift between LilyPond releases.
3. **CI** — GitHub Actions job that compiles every `.ly` under `examples/`
   using the image from step 2.
4. **Sandboxed compile endpoint (DO server)** — implements the contract.
   LilyPond source embeds Guile Scheme, so treat every request as untrusted
   code: per-request container (or locked-down user), CPU/wall-clock timeout,
   memory cap, no network, scratch dir wiped after each job.
5. **GAS integration** — point the Apps Script prototype at the endpoint;
   verify the full pipeline (input → compile → render → display).
6. **MIDI path** — endpoint returns `.midi`. SoundFont is a server-side asset
   (FluidR3_GM.sf2 next to fluidsynth), never user-supplied. Server-side
   WAV/MP3 rendering deferred until there's demand.
7. **Repo hygiene** — gitignore generated PDFs/MIDIs/SVGs once CI compiles
   them on every push.
8. **Docs** — API README, deployment guide, notation patterns reference
   (colored noteheads, kids edition, multi-book output).
9. **Caching by source hash** — add after measuring real compile times;
   implementation is trivial (hash source → cached output dir).
10. **Web UI** — replace GAS only if it becomes a bottleneck.
