\version "2.22.1"

#(set-default-paper-size "letter")
#(set-global-staff-size 20)

\paper {
  ragged-bottom = ##f
  ragged-last-bottom = ##f
  system-system-spacing.basic-distance = #14
  system-system-spacing.minimum-distance = #10
  markup-system-spacing.basic-distance = #8
}

global = {
  \time 4/4
  \key ees \major
  \set Score.barNumberVisibility = #all-bar-numbers-visible
  \override Score.BarNumber.break-visibility = ##(#f #f #t)
}

% ——— I. Allegro vivace — Main Theme ———————————————————————

rhMain = \fixed c' {
  \global
  \tempo "Allegro vivace" 4 = 144
  \mark \markup { \bold "I." \hspace #1 \italic "Allegro vivace" }
  ees'4\fff g' bes' g' |
  aes' g' f' ees' |
  f' g' aes' bes' |
  g'2 ees'2 |
  ees'4 g' bes' g' |
  aes' g' f' ees' |
  f' ees' f' g' |
  ees'1 |
}

lhMain = \fixed c {
  \global
  % March bass: root on beats 1 & 3, chord on beats 2 & 4
  ees,4\fff <g, bes, ees> ees, <g, bes, ees> |
  aes,4 <aes, c ees> f, <f, aes, c> |
  bes,4 <bes, d f> ees, <g, bes, ees> |
  c4 <ees g bes> ees, <g, bes, ees> |
  ees,4 <g, bes, ees> ees, <g, bes, ees> |
  aes,4 <aes, c ees> f, <f, aes, c> |
  bes,4 <bes, d f> ees, <g, bes, ees> |
  ees,1 |
}

% ——— II. Largamente — Russian Imperial Anthem ————————————————

rhAnthem = \fixed c' {
  \global
  \tempo "Largamente" 4 = 60
  \mark \markup { \bold "II." \hspace #1 \italic "Largamente" \hspace #2
                  \fontsize #-2 "(Russian Imperial Anthem)" }
  % Phrase 1
  ees'4\fff ees' f' g' |
  aes' g' f' ees' |
  bes'4 bes' c'' bes' |
  aes'2 g'2 |
  ees'4 ees' f' g' |
  aes' g' f' ees' |
  bes'4 aes' g' f' |
  ees'1 |
  % Phrase 2
  bes'4 bes' c'' bes' |
  aes' g' aes' bes' |
  c''4 c'' des'' c'' |
  bes'2 aes'2 |
  g'4 aes' bes' c'' |
  aes'4 g' aes' bes' |
  ees'4 aes' g' f' |
  ees'1\fermata |
}

lhAnthem = \fixed c {
  \global
  % Stately block chords — half-note rhythm
  % Phrase 1
  <ees, g, bes, ees>2\fff <ees, g, bes, ees>2 |
  <aes, c ees aes>2 <g, bes, ees g>2 |
  <ees, bes, ees g>2 <aes, c ees aes>2 |
  <f, aes, c f>2 <ees, g, bes, ees>2 |
  <ees, g, bes, ees>2 <ees, g, bes, ees>2 |
  <aes, c ees aes>2 <g, bes, ees g>2 |
  <ees, bes, ees g>2 <bes,, f, bes, d>2 |
  <ees,, ees, ees g>1 |
  % Phrase 2
  <ees, bes, ees g>2 <aes, c ees aes>2 |
  <f, aes, c f>2 <g, bes, ees g>2 |
  <aes, c ees aes>2 <aes, des f aes>2 |
  <g, bes, ees g>2 <f, aes, c f>2 |
  <ees, g, bes, ees>2 <f, aes, c f>2 |
  <f, aes, c f>2 <g, bes, ees g>2 |
  <aes, c ees aes>2 <bes,, f, bes, d>2 |
  <ees,, bes,, ees, g, bes,>1\fermata |
}

\book {
  \bookOutputSuffix "finale"
  \header {
    title = "1812 Overture — Finale"
    subtitle = \markup { \fontsize #-2 "Main Theme and Russian Imperial Anthem" }
    composer = \markup { \fontsize #-2 "Pyotr Ilyich Tchaikovsky" }
    tagline = ##f
  }
  \score {
    \new PianoStaff <<
      \new Staff = "right" {
        \clef treble
        \rhMain
        \rhAnthem
      }
      \new Staff = "left" {
        \clef bass
        \lhMain
        \lhAnthem
      }
    >>
    \layout { }
    \midi { }
  }
}
