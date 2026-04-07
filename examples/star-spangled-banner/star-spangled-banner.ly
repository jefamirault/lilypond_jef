\version "2.22.1"

% The Star-Spangled Banner
% 3-part (SAB) with keyboard for rehearsal
% Key: Bb major | Time: 3/4 | Pickup: 1 quarter note

\header {
  title = "The Star-Spangled Banner"
  composer = "John Stafford Smith"
  poet = "Francis Scott Key"
  tagline = ##f
}

global = {
  \key bes \major
  \time 3/4
  \partial 4
}

% ── Soprano ──────────────────────────────────────────────
sopranoMusic = \relative c' {
  \mf
  f8.( d16) |               % Oh
  bes4 d f |                % say can you
  bes2 d8. c16 |            % see by the
  bes4 d, e |    	    % dawn's ear-ly
  f2 f8. f16 | 		    % light, what so
  d'4. c8 bes4 |
  a2 g8. a16 |
  bes4 bes f |
  d bes			% gleaming
  
  f'8. d16 |		% whose broad
  bes4 d f |
  bes2 d8. c16 |
  bes4 d, e |
  f2 f8. f16 |
  d'4. c8 bes4 |
  a2 g8. a16 |
  bes4 bes f |
  d bes
  
  \f
  d'8. d16 |			% And the
  d4 ees f | f2			% rockets' red glare
  ees8 d | c4 d ees | ees2	% the bombs bursting in air
  ees4 | d4. c8 bes4 | a2	% gave proof through the night
  g8. a16 | bes4 d, e | f2	% that our flag was still there
  f4 | bes bes bes8( a)		% Oh, say does that
  g4 g g c ees8( d) c( bes) bes4( a\fermata)	% star-spangled banner yet wave
  f8 f | bes4.\<( c8) d\! es | f2\fermata\ff  	% O'er the land of the free
  bes,8 c d4. ees8 c4 | bes2.\fermata % and the home of the brave
  \bar "|."
}

sopranoLyrics = \lyricmode {
  Oh say, can you see, by the
  dawn's ear -- ly light,
  what so proud -- ly we hailed
  at the twi -- light's last gleam -- ing
  
  Whose broad stripes and bright stars
  through the per -- il -- ous fight,
  o'er the ramp -- parts we watched,
  were so gal -- lant -- ly stream -- ing
  
  And the rock -- et's red glare,
  the bomb burst -- ing in air
  gave proof through the night
  that our flag was still there
  
  Oh, say does that star spang -- led
  ban -- ner yet wave __
  o'er the land __ of the free
  and the home of the brave
  
}

% ── Alto ─────────────────────────────────────────────────
altoMusic = \relative c' {
  d4 |
  % continue...
}

altoLyrics = \lyricmode {
  Oh say, can you see, by the
  dawn's ear -- ly light,
}

% ── Baritone ─────────────────────────────────────────────
bassMusic = \relative c {
  bes4 | 
  % continue...
}

bassLyrics = \lyricmode {
  Oh say, can you see, by the
  dawn's ear -- ly light,
}

% ── Keyboard (rehearsal) ──────────────────────────────────
pianoRH = \relative c'' {
  f4 |
}

pianoLH = \relative c {
  bes4 |
}

rehearsalKeyboard = {
  \new PianoStaff \with {
    instrumentName = \markup { \column { "Keyboard" \small "(rehearsal)" } }
    shortInstrumentName = "Kbd."
  } <<
    \new Staff { \clef treble \global \pianoRH }
    \new Staff { \clef bass   \global \pianoLH }
  >>
}

% ── Soprano book ─────────────────────────────────────────
\book {
  \bookOutputSuffix "soprano"
  \score {
    <<
      \new Staff \with { instrumentName = "Soprano" shortInstrumentName = "S." } <<
        \new Voice = "soprano" { \clef treble \global \sopranoMusic }
        \new Lyrics \lyricsto "soprano" \sopranoLyrics
      >>
      \rehearsalKeyboard
    >>
    \layout { }
    \midi { }
  }
}

% ── Alto book ────────────────────────────────────────────
\book {
  \bookOutputSuffix "alto"
  \score {
    <<
      \new Staff \with { instrumentName = "Alto" shortInstrumentName = "A." } <<
        \new Voice = "alto" { \clef treble \global \altoMusic }
        \new Lyrics \lyricsto "alto" \altoLyrics
      >>
      \rehearsalKeyboard
    >>
    \layout { }
    \midi { }
  }
}

% ── Baritone book ────────────────────────────────────────
\book {
  \bookOutputSuffix "baritone"
  \score {
    <<
      \new Staff \with { instrumentName = "Baritone" shortInstrumentName = "Bar." } <<
        \new Voice = "bass" { \clef bass \global \bassMusic }
        \new Lyrics \lyricsto "bass" \bassLyrics
      >>
      \rehearsalKeyboard
    >>
    \layout { }
    \midi { }
  }
}

% ── Full score book ───────────────────────────────────────
\book {
  \bookOutputSuffix "full-score"
  \score {
    <<
      \new ChoirStaff <<
        \new Staff \with { instrumentName = "Soprano" shortInstrumentName = "S." } <<
          \new Voice = "soprano" { \clef treble \global \sopranoMusic }
          \new Lyrics \lyricsto "soprano" \sopranoLyrics
        >>
        \new Staff \with { instrumentName = "Alto" shortInstrumentName = "A." } <<
          \new Voice = "alto" { \clef treble \global \altoMusic }
          \new Lyrics \lyricsto "alto" \altoLyrics
        >>
        \new Staff \with { instrumentName = "Baritone" shortInstrumentName = "Bar." } <<
          \new Voice = "bass" { \clef bass \global \bassMusic }
          \new Lyrics \lyricsto "bass" \bassLyrics
        >>
      >>
      \rehearsalKeyboard
    >>
    \layout { }
    \midi { }
  }
}
