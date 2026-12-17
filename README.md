# no12

![the opening](screenshots/opening.png)

A pocket operator rhythm machine for norns: sixteen sounds, sixteen steps,
sixteen patterns, and the PO-12's effects, on a screen drawn like its LCD —
the sewing machine and the drummer included.

## Install

- **norns-js**: open the scripts store (the bag button, top right), find it on the *made for
  norns-js* shelf, press **get**, then **restart** when the page asks.
- **norns**: in maiden, `;install https://github.com/pinktentacle/no12`,
  then SYSTEM > RESTART once so its engine is loaded.

## Play

The PO-12 is played with chords — hold a button, press another. On norns a
"finger" points at a button:

| | |
|---|---|
| E1 | move the finger: buttons 1–16, sound, pattern, bpm, FX, write, special |
| K2 | press the button under the finger (hold it for a chord) |
| K2 held, E1 then K3 | a second finger: K3 presses what it points at |
| K3 | play / stop |
| K1 | write, held |
| E2 / E3 | knobs A / B of the sound |
| K1 + K3 | next tempo |

On the screen, the four round shapes on the left show the pattern number. While
the machine plays, the digits at the top right show a dash and the number of
the sound. The two reels, A and B, show the knobs of the sound. The sixteen
dashes under the picture are the beats, and the bright one is the beat that
plays. Below the LCD, the row of small squares is the sixteen buttons, then
the function buttons; the short line under one is the finger.

![no12 playing](screenshots/playing.png)

To choose a sound: finger on *sound*, hold K2, turn E1 to a number, press
K3. To write it: hold K1 and press the steps. Everything in the PO-12's own
guide works the same way.

K1 + K3 steps through the tempos. The name of the one you are in lights at
the top left (HIP-HOP, DISCO or TECHNO), and for a moment the digits show the
bpm.

![choosing the tempo](screenshots/tempo.png)

**Grid** (optional): it plays like the device, with real chords: the sixteen
buttons as 2×2 pads on the left, the function buttons beside them, knobs A
and B as two faders on the right.

On a grid of 64 the buttons are two keys wide and one high, the functions
below them (sound, pattern, bpm, write; special, fx, play), the knobs the
last two rows, from left to right. On a grid of 256 the lower half is the
pattern: sixteen steps across, eight sounds down (1 to 8, or 9 to 16 when
the sound chosen is one of them), a key to write or clear a step.

## Credits

Began as a port of [ulnd/po-12](https://github.com/ulnd/po-12), Jake
Chvatal's browser version of the PO-12 (MIT). pocket operator and PO-12 are
Teenage Engineering's; this is not affiliated with them, and is for personal
use.

Licence: MIT, see [LICENSE](LICENSE).
