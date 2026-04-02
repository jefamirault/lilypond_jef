\version "2.22.1"

\header {
  title = "Hello LilyPond"
  composer = "Test"
}

\relative c' {
  \time 4/4
  \key c \major
  c4 d e f |
  g2 g |
  a4 a a a |
  g1 |
  a4 a a a |
  g1 |
  f4 f f f |
  e2 e |
  d4 d d d |
  c1 |
}
