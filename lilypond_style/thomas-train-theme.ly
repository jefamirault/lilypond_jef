\version "2.20.0"

#(set-default-paper-size "letter")
#(set-global-staff-size 32)

% Boomwhacker colors by pitch: C=red, D=orange, E=yellow, F=lime, G=green, A=purple, B=pink
#(define pitch-colors
   (vector
    '(1.00 0.15 0.15)  ; C - red
    '(1.00 0.56 0.00)  ; D - orange
    '(1.00 0.90 0.00)  ; E - yellow
    '(0.42 0.79 0.00)  ; F - lime green
    '(0.00 0.65 0.29)  ; G - green
    '(0.41 0.34 0.71)  ; A - purple
    '(0.75 0.14 0.57)  ; B - pink
    ))

% Blend two RGB color lists by factor t (0=c1, 1=c2)
#(define (blend-colors c1 c2 t)
   (map (lambda (a b) (+ (* (- 1 t) a) (* t b))) c1 c2))

% Interpolate color for a pitch, blending toward adjacent note color for accidentals
#(define (pitch->color pitch)
   (let* ((name (ly:pitch-notename pitch))
          (alt  (exact->inexact (ly:pitch-alteration pitch)))
          (base (vector-ref pitch-colors name)))
     (cond
       ((> alt 0) (blend-colors base (vector-ref pitch-colors (modulo (+ name 1) 7)) alt))
       ((< alt 0) (blend-colors base (vector-ref pitch-colors (modulo (- name 1) 7)) (- alt)))
       (else base))))

#(define (make-colored-notehead grob)
   (let* ((cause   (ly:grob-property grob 'cause))
          (pitch   (ly:event-property cause 'pitch))
          (col     (pitch->color pitch))
          (stil    (ly:note-head::print grob))
          (outline (ly:stencil-scale stil 1.15 1.15))
          (fill    (stencil-with-color
                    (ly:stencil-translate
                     (ly:stencil-scale stil 0.85 0.85)
                     (cons 0.2 0))
                    col)))
     (ly:stencil-add outline fill)))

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
    \override BarNumber.font-size = #-1
    proportionalNotationDuration = #(ly:make-moment 1/8)
  }
}

legend = \markup \fill-line {
  \column {
    \line {
      \with-color #'(1.00 0.15 0.15) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " C  "
      \with-color #'(1.00 0.56 0.00) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " D  "
      \with-color #'(1.00 0.90 0.00) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " E  "
      \with-color #'(0.42 0.79 0.00) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " F  "
      \with-color #'(0.00 0.65 0.29) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " G  "
      \with-color #'(0.41 0.34 0.71) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " A  "
      \with-color #'(0.75 0.14 0.57) \filled-box #'(0 . 1.5) #'(0 . 1.5) #0
      " B"
    }
  }
}

global = {
  \time 4/4
  \tempo 4 = 84
  \key c \major
  \set Score.barNumberVisibility = #all-bar-numbers-visible
}

right = \relative c' {
  \global
  \override NoteHead.stencil = #make-colored-notehead

  % Fill in right hand notes here
  g'8 a b c4 d8 e r | aes,1
  a!8 f a g~ g4 r8. gis16
  a8 f f a16 g~8. fis16 g fis g fis
  g4 g8 r r8. fis16 g fis g8
  aes4 aes8 r r16 ees ees8 f fis
  g4 bes f g | aes8 r r4 r8 aes g ges
  f4 a16 f a8 bes4 des
}

left = \fixed c {
  \global
  \override NoteHead.stencil = #make-colored-notehead

  % Fill in left hand notes here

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
    title = \markup { \fontsize #-3 "Thomas the Tank Engine Theme" }
    tagline = ##f
  }
  \score {
    \new PianoStaff <<
      \new Staff = "right" \right
      \new Staff = "left" { \clef bass \left }
    >>
    \scoreLayout
    \midi {}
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
    title = \markup { \fontsize #-3 "Thomas the Tank Engine Theme" }
    subtitle = \markup { \fontsize #-2 "(Right Hand)" }
    tagline = ##f
  }
  \score {
    \new Staff = "right" \right
    \scoreLayout
  }
  \markup \vspace #1
  \markup \fill-line {
    \fontsize #-5 \line {
      \with-color #'(1.00 0.15 0.15) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " C  "
      \with-color #'(1.00 0.56 0.00) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " D  "
      \with-color #'(1.00 0.90 0.00) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " E  "
      \with-color #'(0.42 0.79 0.00) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " F  "
      \with-color #'(0.00 0.65 0.29) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " G  "
      \with-color #'(0.41 0.34 0.71) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " A  "
      \with-color #'(0.75 0.14 0.57) \filled-box #'(0 . 1.2) #'(0 . 1.2) #0
      " B"
    }
  }
}
