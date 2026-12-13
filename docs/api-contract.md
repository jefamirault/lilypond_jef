# Compile API Contract (v1)

Single-purpose service: accept LilyPond source, return compiled output.
Runs on the DO server. All responses are JSON except where noted.

## Design notes

- **JSON + base64 for outputs.** One LilyPond source can legitimately produce
  several files (multi-page SVG, `\bookOutputSuffix` books, `.midi` alongside
  a score), so the response is always a file list, even for a single PDF.
  JSON-with-base64 was chosen over multipart because the first client is
  Google Apps Script, where `UrlFetchApp` + `Utilities.base64Decode` handles
  this trivially and multipart parsing does not.
- **One format per request.** A client wanting SVG *and* PDF makes two
  requests. Keeps the API and the sandbox invocation simple; revisit if it
  becomes chatty in practice.
- **Compilation is untrusted code execution.** LilyPond embeds Guile Scheme.
  The contract therefore bakes in hard limits (source size, wall-clock
  timeout) so clients can be written against known failure modes, and the
  server runs every job in an isolated sandbox (see ROADMAP step 4).

## Authentication

Every request must include an API key header:

```
X-API-Key: <key>
```

Missing/invalid key → `401`. Keys are provisioned manually on the server for
now (env var or keys file); no self-serve signup in v1.

## Endpoints

### `POST /v1/compile`

Request body:

```json
{
  "source": "\\version \"2.22.1\"\n{ c'4 d' e' f' }",
  "format": "svg"
}
```

| Field    | Type   | Required | Notes                                        |
|----------|--------|----------|----------------------------------------------|
| `source` | string | yes      | UTF-8 LilyPond source. Max 100 KB.           |
| `format` | string | yes      | One of `"svg"`, `"png"`, `"pdf"`, `"midi"`.  |

`format: "midi"` compiles normally and returns only `.midi` files; the source
must contain a `\midi { }` block or the result is a `422` with an explanatory
message in `log`.

Success — `200`:

```json
{
  "files": [
    {
      "name": "output.svg",
      "mime": "image/svg+xml",
      "data": "<base64>"
    }
  ],
  "log": "GNU LilyPond 2.22.1\nProcessing ...",
  "lilypond_version": "2.22.1",
  "compile_ms": 1840
}
```

- `files` is ordered as LilyPond emitted them (page order / book order).
- `name` is the server-generated output filename (e.g.
  `output-two-hands.pdf` when `\bookOutputSuffix "two-hands"` is used) —
  clients should treat it as a label, not a path.
- `log` is combined stdout/stderr from LilyPond; present on success too,
  since warnings (bar-check failures, collisions) matter to users.

### `GET /v1/health`

No auth. `200` with:

```json
{ "status": "ok", "lilypond_version": "2.22.1" }
```

## Errors

All errors:

```json
{ "error": "<machine_readable_code>", "message": "<human readable>", "log": "<lilypond output, when applicable>" }
```

| Status | `error`            | When                                                        |
|--------|--------------------|-------------------------------------------------------------|
| 400    | `bad_request`      | Malformed JSON, missing/unknown fields, unknown `format`.   |
| 401    | `unauthorized`     | Missing or invalid `X-API-Key`.                             |
| 413    | `source_too_large` | `source` exceeds 100 KB.                                    |
| 422    | `compile_failed`   | LilyPond exited non-zero, or produced no output files. `log` contains the compiler output — this is the payload users need to fix their source. |
| 429    | `rate_limited`     | Over per-key limit. `Retry-After` header set (seconds).     |
| 500    | `internal`         | Server bug / sandbox failure unrelated to the source.       |
| 504    | `timeout`          | Compile exceeded the wall-clock limit.                      |

`422` vs `504` matters to clients: a `422` means "fix your source", a `504`
means "your source may be fine but too expensive — simplify or split it."

## Limits (v1)

| Limit                  | Value  | Rationale                                    |
|------------------------|--------|----------------------------------------------|
| Max source size        | 100 KB | Largest current example is < 10 KB.          |
| Wall-clock timeout     | 30 s   | Local examples compile in 1–5 s.             |
| Max total output size  | 20 MB  | Multi-page SVGs are the biggest outputs; stays well under GAS's 50 MB `UrlFetchApp` response cap after base64 (+33%). |
| Rate limit             | 10 req/min per key | Prototype-scale; enforced server-side. |

## Out of scope for v1

- WAV/MP3 rendering (fluidsynth) — MIDI files only; audio is a separate
  endpoint later if wanted.
- Multiple formats per request.
- Include files / multi-file projects — `source` is one self-contained file;
  `\include` of server paths must be blocked by the sandbox.
- Async job queue — requests are synchronous; the 30 s timeout makes this
  acceptable. Revisit if scores routinely take longer.
