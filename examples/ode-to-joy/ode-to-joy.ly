\version "2.22.1"

#(set-default-paper-size "letter")
#(set-global-staff-size 32)

\paper {
  ragged-bottom = ##f
  ragged-last-bottom = ##f
}

\header {
  title = "Ode to Joy"
  composer = "Ludwig van Beethoven"
  arranger = "Arr. for beginner piano"
  tagline = ##f
}

global = {
  \time 4/4
  \tempo "Moderato" 4 = 108
  \key c \major
}

right = \relative c' {
  \global
  % Main theme
  e4 e f g |
  g f e d |
  c c d e |
  e4. d8 d2 |

  e4 e f g |
  g f e d |
  c c d e |
  d4. c8 c2 |

  % B section
  d4 d e c |
  d e8 f e4 c |
  d e8 f e4 d |
  c d g,2 |

  % Return to theme
  e'4 e f g |
  g f e d |
  c c d e |
  d4. c8 c2 |
}

left = \relative c {
  \global
  % Simple whole notes and half notes
  c1 |
  g |
  c2 g |
  c1 |

  c |
  g |
  c2 g |
  g c |

  g1 |
  c |
  g |
  c2 g |

  c1 |
  g |
  c2 g |
  g c |
}

\score {
  \new PianoStaff <<
    \new Staff = "right" \with {
      instrumentName = ""
    } \right
    \new Staff = "left" \with {
      instrumentName = ""
    } { \clef bass \left }
  >>
  \layout {
    ragged-last = ##f
  }
  \midi { }
}
