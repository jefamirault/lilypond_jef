\version "2.20.0"

#(set-default-paper-size "letter")

% ============================================================
% STYLE 1: Finger-number circle noteheads (Ode to Joy style)
%   - Circle noteheads colored by finger number
%   - Number printed inside circle
%   - No rhythm (stems/flags/beams hidden)
%   - Best for: absolute beginners, fixed C-position hand
% ============================================================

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
            (name  (ly:pitch-notename pitch))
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

#(define rh-fingers (vector 1 2 3 4 5 0 0))
#(define lh-fingers (vector 5 4 3 2 1 0 0))

% ============================================================
% STYLE 2: Boomwhacker pitch colors, outlined standard noteheads
%          (Thomas the Train style)
%   - Standard notehead shape with black outline
%   - Colored by pitch (C=red, D=orange, ... cycling)
%   - Accidentals blend between adjacent pitch colors
%   - Proportional spacing to visualize rhythm
%   - Best for: early learners, non-fixed-position songs
% ============================================================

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

#(define (blend-colors c1 c2 t)
   (map (lambda (a b) (+ (* (- 1 t) a) (* t b))) c1 c2))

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
          (dur-log (ly:grob-property grob 'duration-log))
          (open?   (< dur-log 2))  ; whole (0) or half (1) are hollow noteheads
          (outline (ly:stencil-scale stil 1.15 1.15))
          (fill    (stencil-with-color
                    (ly:stencil-translate
                     (ly:stencil-scale stil
                       (if open? 1.10 0.85)
                       (if open? 1.10 0.85))
                     (if open? (cons 0 0) (cons 0.2 0)))
                    col)))
     (ly:stencil-add outline fill)))

% ============================================================
% STYLE 3: Pitch colors only, standard noteheads, no outline
%   - Standard notehead shape
%   - Colored by pitch, no black outline
%   - Best for: intermediate — color as a reminder, not a crutch
% ============================================================

#(define (notehead-color grob)
   (let* ((cause (ly:grob-property grob 'cause))
          (pitch (ly:event-property cause 'pitch)))
     (pitch->color pitch)))

% ============================================================
% COMMON
% ============================================================

noRhythm = {
  \override Stem.stencil  = ##f
  \override Flag.stencil  = ##f
  \override Dots.stencil  = ##f
  \override Beam.stencil  = ##f
  \override Tie.stencil   = ##f
}

global = {
  \time 4/4
  \key c \major
}

% ============================================================
% MUSIC
% ============================================================

% --- Style 1: C-position, no rhythm ---

styleARight = \relative c' {
  \global
  \noRhythm
  \override NoteHead.stencil = #(make-finger-notehead rh-fingers)
  \override NoteHead.layer   = #2
  \override StaffSymbol.layer = #3
  \override BarLine.layer    = #3
  c4 d e f | g e c2 | d4 e f g | e c c1
}

styleALeft = \fixed c {
  \global
  \noRhythm
  \override NoteHead.stencil = #(make-finger-notehead lh-fingers)
  \override NoteHead.layer   = #2
  \override StaffSymbol.layer = #3
  \override BarLine.layer    = #3
  c1 | g | c2 g | c1
}

% --- Style 2: Boomwhacker colors, with rhythm ---
% Includes: whole, half, quarter, eighth, sixteenth

styleBRight = \relative c' {
  \global
  \override NoteHead.stencil = #make-colored-notehead
  c1 |
  c2 d2 |
  c4 d e f |
  g8 a g f e4 r4 |
  c16 d e f e8 d c2 |
}

styleBLeft = \fixed c {
  \global
  \override NoteHead.stencil = #make-colored-notehead
  c1 |
  c2 g2 |
  c2 g2 |
  c4 g c g |
  c1 |
}

% --- Style 3: Pitch color only ---

styleCRight = \relative c' {
  \global
  \override NoteHead.color = #notehead-color
  c4 e g2 |
  f8 e d c d2 |
  e8. f16 g4 a8 g f e |
  c1 |
}

styleCLeft = \relative c {
  \global
  \override NoteHead.color = #notehead-color
  \clef bass
  c4 e g2 |
  f,2 g |
  c4 g' e c |
  c1 |
}

% --- Style 4: Standard notation ---

styleDRight = \relative c' {
  \global
  c8 d e f g4. a8 |
  b4 c2. |
  c8. b16 a4 g8 f e d |
  c1 |
}

styleDLeft = \relative c {
  \global
  \clef bass
  c8 g' e g c,4 f |
  g,8 b d g g,4 g' |
  c,8 g' e g f, a' f a |
  c,1 |
}

% ============================================================
% LEGENDS
% ============================================================

fingerLegend = \markup \fill-line {
  \line {
    \with-color #'(0.90 0.10 0.10) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " Thumb (1)  "
    \with-color #'(1.00 0.55 0.00) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " Index (2)  "
    \with-color #'(0.80 0.68 0.00) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " Middle (3)  "
    \with-color #'(0.13 0.55 0.13) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " Ring (4)  "
    \with-color #'(0.12 0.56 1.00) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " Pinky (5)"
  }
}

boomLegend = \markup \fill-line {
  \line {
    \with-color #'(1.00 0.15 0.15) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " C  "
    \with-color #'(1.00 0.56 0.00) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " D  "
    \with-color #'(1.00 0.90 0.00) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " E  "
    \with-color #'(0.42 0.79 0.00) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " F  "
    \with-color #'(0.00 0.65 0.29) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " G  "
    \with-color #'(0.41 0.34 0.71) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " A  "
    \with-color #'(0.75 0.14 0.57) \filled-box #'(0 . 1.3) #'(0 . 1.3) #0 " B"
  }
}

% ============================================================
% SCORE LAYOUTS
% ============================================================

noRhythmLayout = \layout {
  ragged-last = ##f
  \context {
    \Score
    \omit TimeSignature
    \override BarNumber.break-visibility = ##(#f #f #f)
  }
}

proportionalLayout = \layout {
  ragged-last = ##f
  \context {
    \Score
    \omit TimeSignature
    \override BarNumber.break-visibility = ##(#f #f #f)
    proportionalNotationDuration = #(ly:make-moment 1/8)
  }
}

standardLayout = \layout {
  ragged-last = ##f
  \context {
    \Score
    \override BarNumber.break-visibility = ##(#f #f #f)
  }
}

% ============================================================
% BOOKS
% ============================================================

\book {
  \bookOutputSuffix "one-hand"
  \paper {
    #(layout-set-staff-size 38)
    ragged-bottom       = ##f
    ragged-last-bottom  = ##f
    system-system-spacing.basic-distance   = #14
    markup-system-spacing.basic-distance   = #5
    score-markup-spacing.basic-distance    = #5
  }
  \header {
    title   = \markup { \fontsize #-2 "Piano Style Guide — One Hand" }
    tagline = ##f
  }

  \markup \bold "Style 1 — Finger numbers, no rhythm (C position)"
  \markup \vspace #0.5
  \score { \new Staff \styleARight \noRhythmLayout }
  \markup \vspace #0.3
  \fingerLegend
  \markup \vspace #1.5

  \markup \bold "Style 2 — Boomwhacker colors, proportional rhythm"
  \markup \vspace #0.5
  \score { \new Staff \styleBRight \proportionalLayout }
  \markup \vspace #0.3
  \boomLegend
  \markup \vspace #1.5

  \markup \bold "Style 3 — Pitch colors, standard noteheads"
  \markup \vspace #0.5
  \score { \new Staff \styleCRight \standardLayout }
  \markup \vspace #0.3
  \boomLegend
  \markup \vspace #1.5

  \markup \bold "Style 4 — Standard notation"
  \markup \vspace #0.5
  \score { \new Staff \styleDRight \standardLayout }
}

\book {
  \bookOutputSuffix "two-hands"
  \paper {
    #(layout-set-staff-size 28)
    ragged-bottom       = ##f
    ragged-last-bottom  = ##f
    system-system-spacing.basic-distance   = #14
    markup-system-spacing.basic-distance   = #5
    score-markup-spacing.basic-distance    = #5
  }
  \header {
    title   = \markup { \fontsize #-2 "Piano Style Guide — Two Hands" }
    tagline = ##f
  }

  \markup \bold "Style 1 — Finger numbers, no rhythm (C position)"
  \markup \vspace #0.5
  \score {
    \new PianoStaff <<
      \new Staff \styleARight
      \new Staff { \clef bass \styleALeft }
    >>
    \noRhythmLayout
  }
  \markup \vspace #0.3
  \fingerLegend
  \markup \vspace #1.5

  \markup \bold "Style 2 — Boomwhacker colors, proportional rhythm"
  \markup \vspace #0.5
  \score {
    \new PianoStaff <<
      \new Staff \styleBRight
      \new Staff { \clef bass \styleBLeft }
    >>
    \proportionalLayout
  }
  \markup \vspace #0.3
  \boomLegend
  \markup \vspace #1.5

  \markup \bold "Style 3 — Pitch colors, standard noteheads"
  \markup \vspace #0.5
  \score {
    \new PianoStaff <<
      \new Staff \styleCRight
      \new Staff \styleCLeft
    >>
    \standardLayout
  }
  \markup \vspace #0.3
  \boomLegend
  \markup \vspace #1.5

  \markup \bold "Style 4 — Standard notation"
  \markup \vspace #0.5
  \score {
    \new PianoStaff <<
      \new Staff \styleDRight
      \new Staff \styleDLeft
    >>
    \standardLayout
  }
}
