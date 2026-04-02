# LilyPond Test

## Project
Sheet music generation using LilyPond. Exploring notation compilation and building toward a web app.

## Architecture
- **GAS web app** — frontend/UI prototype (Google Apps Script)
- **DO server** — hosts a LilyPond compile endpoint (POST .ly source, returns SVG/PNG)
- **Future** — Rails web app, possibly Go + Gin

## LilyPond
- Version: 2.22.1
- Compile to SVG: `lilypond --svg -o output input.ly`
- Compile to PDF: `lilypond -o output input.ly`
- Multiple PDFs from one file: use `\book { \bookOutputSuffix "name" ... }` blocks
- MIDI output: include `\midi { }` in the `\score` block
- MIDI playback requires a SoundFont (.sf2) — e.g. FluidR3_GM.sf2
- Convert MIDI to WAV: `fluidsynth -ni FluidR3_GM.sf2 input.midi -F output.wav`
- Docs: https://lilypond.org/doc/v2.22/Documentation/notation/index

## Scheme / Custom Noteheads
- Custom notehead stencils: override `NoteHead.stencil` with a lambda receiving the grob
- Get pitch from grob: `(ly:event-property (ly:grob-property grob 'cause) 'pitch)`
- Get note name (0=C … 6=B): `(ly:pitch-notename pitch)`
- Draw colored circle: `(stencil-with-color (make-circle-stencil radius thickness filled) color)`
- Center a stencil: `(ly:stencil-aligned-to (ly:stencil-aligned-to s X CENTER) Y CENTER)`
- Colors as RGB lists: `'(r g b)` with values 0.0–1.0
- Layer ordering to keep staff lines over noteheads: `\override NoteHead.layer = #2`, `\override StaffSymbol.layer = #3`
- Move a note to another staff: `\change Staff = "staffname"`
- Fixed octave mode (avoids relative mode surprises): `\fixed c { ... }`
- Per-book staff size: `\paper { #(layout-set-staff-size 44) }` inside `\book`

## Kids Edition Pattern (`examples/ode-to-joy-kids.ly`)
- Colored noteheads by finger number (1=red, 2=orange, 3=gold, 4=green, 5=blue)
- Finger number printed in white sans-serif inside each notehead
- No stems, flags, dots, beams — horizontal spacing indicates rhythm
- Two output versions compiled from one file:
  - `ode-to-joy-kids-two-hands.pdf` — grand staff, staff-size 32
  - `ode-to-joy-kids-right-hand.pdf` — treble only, staff-size 44

## Directory Structure
- `examples/` — sample .ly files for testing notation
