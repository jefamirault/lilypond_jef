\version "2.22.1"

#(set-default-paper-size "letter")
#(set-global-staff-size 32)

% Colors by finger number: 1=red, 2=orange, 3=gold, 4=green, 5=blue
#(define finger-colors
   (vector
    '(0 0 0)
    '(0.90 0.10 0.10)
    '(1.00 0.55 0.00)
    '(0.80 0.68 0.00)
    '(0.13 0.55 0.13)
    '(0.12 0.56 1.00)))

#(define (make-finger-notehead finger-map)
   (lambda (grob)
     (let* ((cause (ly:grob-property grob 'cause))
            (pitch (ly:event-property cause 'pitch))
            (name (ly:pitch-notename pitch))
            (finger (vector-ref finger-map name))
            (col (vector-ref finger-colors finger))
            (outline (make-circle-stencil 0.95 0.13 #f))
            (fill (stencil-with-color
                   (make-circle-stencil 0.89 0 #t)
                   col))
            (num (grob-interpret-markup grob
                   (markup #:with-color white
                           #:fontsize -3 #:bold #:sans
                           (number->string finger))))
            (num-centered
              (ly:stencil-aligned-to
                (ly:stencil-aligned-to num X CENTER)
                Y CENTER)))
       (ly:stencil-add outline fill num-centered))))

% Right hand C position: C=1, D=2, E=3, F=4, G=5
#(define rh-fingers (vector 1 2 3 4 5 0 0))

% Left hand C position: C=5, D=4, E=3, F=2, G=1
#(define lh-fingers (vector 5 4 3 2 1 0 0))

noRhythm = {
  \override Stem.stencil = ##f
  \override Flag.stencil = ##f
  \override Dots.stencil = ##f
  \override Beam.stencil = ##f
  \override Tie.stencil = ##f
}

scoreLayout = \layout {
  ragged-last = ##f
  \context {
    \Score
    \omit TimeSignature
    \override BarNumber.break-visibility = ##(#f #f #t)
    \override BarNumber.font-size = #-3
  }
}

legend = \markup \fill-line {
  \column {
    \line {
      \with-color #'(0.90 0.10 0.10) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " Thumb (1)  "
      \with-color #'(1.00 0.55 0.00) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " Index (2)  "
      \with-color #'(0.80 0.68 0.00) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " Middle (3)  "
      \with-color #'(0.13 0.55 0.13) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " Ring (4)  "
      \with-color #'(0.12 0.56 1.00) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " Pinky (5)"
    }
  }
}

global = {
  \time 4/4
  \key c \major
  \set Score.barNumberVisibility = #all-bar-numbers-visible
}

right = \relative c' {
  \global
  \noRhythm
  \override NoteHead.stencil = #(make-finger-notehead rh-fingers)
  \override NoteHead.layer = #2
  \override StaffSymbol.layer = #3
  \override BarLine.layer = #3

  % Main theme — fanfare arpeggio up, then stepwise descent
  c4 e g e | f e d c |
  d4 e f g | e2 c2   |

  c4 e g e | f e d c |
  d4 c d e | c1       |

  % Development — stepwise, builds tension
  e4 f g f | e d c d |
  g4 f e f | g g f e |

  % Return — grand and triumphant
  f4 e d e | f g e c |
  d4 e f e | c1       |
}

left = \fixed c {
  \global
  \noRhythm
  \override NoteHead.stencil = #(make-finger-notehead lh-fingers)
  \override NoteHead.layer = #2
  \override StaffSymbol.layer = #3
  \override BarLine.layer = #3

  c1 | g, | c2 g, | c1 |
  c  | g, | c2 g, | c1 |
  g,1 | g, | c | c |
  g,1 | c | g,2 c | c1 |
}

\paper {
  ragged-bottom = ##f
  ragged-last-bottom = ##f
  system-system-spacing.basic-distance = #10
  system-system-spacing.minimum-distance = #8
  system-system-spacing.padding = #1
  markup-system-spacing.basic-distance = #6
}

\book {
  \bookOutputSuffix "two-hands"
  \header {
    title = "1812 Overture"
    composer = \markup { \fontsize #-2 "Pyotr Ilyich Tchaikovsky" }
    tagline = ##f
  }
  \score {
    \new PianoStaff <<
      \new Staff = "right" \right
      \new Staff = "left" { \clef bass \left }
    >>
    \scoreLayout
  }
  \markup \vspace #1
  \legend
}

\book {
  \bookOutputSuffix "right-hand"
  \paper {
    #(layout-set-staff-size 44)
    ragged-bottom = ##f
    ragged-last-bottom = ##f
    system-system-spacing.basic-distance = #10
    system-system-spacing.minimum-distance = #8
    system-system-spacing.padding = #1
    markup-system-spacing.basic-distance = #6
  }
  \header {
    title = "1812 Overture"
    subtitle = \markup { \fontsize #-2 "(Right Hand)" }
    composer = \markup { \fontsize #-2 "Pyotr Ilyich Tchaikovsky" }
    tagline = ##f
  }
  \score {
    \new Staff = "right" \right
    \scoreLayout
  }
  \markup \vspace #1
  \markup \fill-line {
    \fontsize #-5 \line {
      \with-color #'(0.90 0.10 0.10) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " Thumb (1)  "
      \with-color #'(1.00 0.55 0.00) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " Index (2)  "
      \with-color #'(0.80 0.68 0.00) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " Middle (3)  "
      \with-color #'(0.13 0.55 0.13) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " Ring (4)  "
      \with-color #'(0.12 0.56 1.00) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " Pinky (5)"
    }
  }
}
