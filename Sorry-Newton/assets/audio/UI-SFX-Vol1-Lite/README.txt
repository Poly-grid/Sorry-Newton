UI SFX Vol.1 - LITE (free sampler)
==================================

32 sounds - 8 UI actions - 4 themes
44.1 kHz / 16-bit / stereo WAV, plus the whole set again as OGG Vorbis


TWO FORMATS
-----------
  <theme>/      44.1 kHz 16-bit stereo WAV - the masters
  OGG/<theme>/  the same files as OGG Vorbis, about 81% smaller

Identical folder structure and identical filenames in both, so you can point
your project at whichever tree suits it and change nothing else. WAV if you
want the uncompressed masters or your engine re-encodes on import anyway; OGG
for web builds and anywhere download size is the constraint.

The OGG encode is deliberately conservative - measured spectral similarity to
the WAV masters is 0.9998, because UI sounds are mostly sharp attacks and
those are the first thing a cheap encode smears.


WHAT IS IN HERE
---------------
  01_Minimal     Clean, restrained, modern-app. Sine and triangle cores, no distortion.
  02_Retro       Chiptune. Pulse waves, bitcrushed, arcade phrasing.
  03_SciFi       Hi-tech holographic. FM operators, filter sweeps, short plate tails.
  04_Soft        Warm and cosy. Wooden mallet tones, gentle attacks, roomy reverb.

Every theme contains the same filenames. Swapping your game from one voice to
another is a matter of pointing at a different folder - no renaming, no
re-wiring, no gaps.


HOW IT IS MIXED
---------------
Files are NOT normalised to a flat peak. Each sound is gain-staged by the job
it does, so the pack arrives balanced against itself:

   -24.0 dBFS   hover
   -12.0 dBFS   select
   -11.0 dBFS   toggle_on
   -10.0 dBFS   click
   -10.0 dBFS   cancel
	-8.0 dBFS   confirm
	-6.0 dBFS   error
	-6.0 dBFS   success

Drop them in at unity gain and the relationship between a hover and a level-up
is already correct. Ride one master fader for the whole UI bus.

Reverb is applied by role, not uniformly. Anything a player can trigger
repeatedly - hover, scroll, slider, keystrokes - is dry, so tails never stack
up under a moving cursor. Only one-shot events carry a room.


FILE MAP
--------

  01_Core_Interaction/
	click.wav              Primary button press. The default confirm-nothing tap.
	hover.wav              Cursor enters a control. Deliberately near-subliminal.
	select.wav             An item in a list or grid becomes the active choice.
	confirm.wav            Positive commit. Rising gesture.
	cancel.wav             Dismiss without committing. Falling gesture.
	toggle_on.wav          Switch, checkbox or radio turning on.

  02_Feedback/
	error.wav              Invalid input or blocked action.
	success.wav            Operation finished correctly.


WANT THE REST
-------------
The full pack adds the reward, transition and window sounds - coins, level-ups,
unlocks, whooshes, page turns - plus alternate takes on every high-repetition
action. 236 files instead of 32.


index.csv lists every file with its length, level and intended use.

See LICENSE.txt for terms. Royalty-free, commercial use included.
