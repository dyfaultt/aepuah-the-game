"""Render Dylan M's stereo sound bank as 16-bit PCM. No external libraries."""
from array import array
from math import exp, sin, sqrt, tanh, tau
from pathlib import Path
from random import Random
import sys
import wave

RATE = 44100
ROOT = Path(__file__).resolve().parents[1] / "game" / "sound"


class Clip:
    """Layer pitched transients and filtered air with mono-compatible stereo motion."""

    def __init__(self, name, duration):
        self.name = name
        self.rng = Random(name)
        self.n = round(RATE * duration)
        self.lr = [[0.] * self.n for channel in range(2)]

    def add(self, at, life, hz, amp, end=None, pan=0., to=None, attack=.001,
            decay=2., air=False, fm=0.):
        offset = round(at * RATE)
        phase = low = high = 0.
        left, right = self.lr
        for j in range(min(self.n - offset, round(life * RATE))):
            t = j / RATE
            u = t / life
            f = hz if end is None else end + (hz - end) * (1 - u)**4
            if air:
                low += (self.rng.uniform(-1., 1.) - low) * (1 - exp(-tau*f / RATE))
                high += (low - high) * (1 - exp(-tau*f*.22 / RATE))
                sample = (low - high) * (5600 / f)**.4
            else:
                phase += tau * f / RATE
                sample = sin(phase + fm * (1 - u)**2 * sin(phase * 2.012))
            sample *= amp * min(1., t / attack, (life - t) / .003) * (1 - u)**decay
            p = pan if to is None else pan + (to - pan) * u
            left[offset + j] += sample * sqrt(1. - p)
            right[offset + j] += sample * sqrt(1. + p)

    def impact(self, at, amp, bass=57.):
        # A low, centered transient with harmonics for laptop speakers.
        self.add(at, .093, 327, .92*amp, 94, fm=.6)
        self.add(at+.01, .46, bass*2.2, amp, bass, attack=.009, decay=2.1)
        self.add(at+.01, .25, bass*3.9, .37*amp, 2*bass, attack=.01)
        self.add(at, .15, 5400, .98*amp, 450, air=True, decay=3.8)

    def save(self, space=.14, peak=.58):
        data = array("h")
        for j, (l, r) in enumerate(zip(*self.lr)):
            # Short cross-reflections, keeping the initial attack dry and clear.
            for k, ch in enumerate((l, r)):
                for delay, gain in ((1301, 1.), (2607, .64), (4765, .39)):
                    if j >= delay:
                        ch += self.lr[1-k][j-delay] * gain * space
                fade = min(1., (self.n-1-j)/420., j/8.)
                data.append(round(32766 * peak * fade * tanh(ch)))
        if sys.byteorder != "little":
            data.byteswap()
        with wave.open(str(ROOT / f"vc_{self.name}.wav"), "wb") as f:
            f.setparams((2, 2, RATE, 0, "NONE", ""))
            f.writeframes(data.tobytes())


# Keyboard, spring return, and the brushed-aluminum lid opening.
c = Clip("key", .091)
c.add(0, .012, 4900, 1.36, 920, air=True)
c.add(0, .028, 630, .68, 555)
c.add(.004, .051, 292, .39)
c.add(.026, .025, 4000, .44, air=True, pan=.17)
c.add(.028, .015, 1150, .24)
c.save(.03)
c = Clip("open", .31)
c.add(0, .056, 490, .61, 136, fm=1.)
c.add(.006, .19, 340, .64, 4350, -.32, .32, attack=.055, air=True)
for i, f in enumerate((587, 881, 1319)):
    c.add(.043 + i*.032, .12, f*.89, .26, f, -.4+.4*i, fm=.26)
c.save()
c = Clip("accept", .365)
c.add(0, .06, 720, .51, 204, fm=.47)
c.add(0, .042, 4100, 1., 1150, air=True)
c.add(.031, .15, 659, .36, pan=-.31)
c.add(.087, .23, 988, .34, pan=.32)
c.save()
c = Clip("glitch", .36)
for i in range(5):
    c.add(i*.047, .065, 642*.71**i, .57, pan=(-1)**i*.33, fm=1.17)
    c.add(i*.047, .023, 3680, .61, 321, air=True)
c.save()

# Claude cuts the signal to black and lands at 0.16 s. Codex retraces
# the same gesture in the other direction with a sharper digital edge.
for swap in (False, True):
    c = Clip("swap" if swap else "blink", .82)
    side = .78 if swap else -.78
    c.add(0, .11, 210, .41, 1220, side, -side, fm=.52)
    c.add(.003, .113, 540, .93, 6720, side, -side, .057, .5, air=True)
    c.add(.011, .11, 794, .42, 116, -side, side, fm=.41)
    c.impact(.156, 1.32, 73 if swap else 54)
    for i in range(5):
        c.add(.169+i*.033, .074, 6900, .52/(1+i*.31), 620, side*(-1)**i, air=True)
    c.add(.156, .39, 4280, .63, 270, -side, side, air=True)
    for i, f in enumerate((1175, 880, 659) if swap else (220, 330, 554)):
        c.add(.173+.029*i, .4, f, .22, pan=side*(1-i), fm=.67 if swap else .16)
    c.save(.11, .63)

# The shield bends upward like a glass bell. Force Quit tears down the
# inverse intervals with an abrupt stop and one final bass click.
c = Clip("shield", .57)
c.impact(0, .64, 93)
for i, f in enumerate((293.66, 440., 880., 1318.5)):
    c.add(.008 + .012*i, .43, f*.85, .26, f, -.42+.28*i, attack=.007, fm=.31)
c.add(0, .34, 600, .8, 5500, -.51, .51, .1, air=True)
c.save(.21)
c = Clip("link", .42)
c.add(0, .09, 156, .64, 73, fm=.91)
for i, f in enumerate((1175., 784., 1175., 1568.)):
    c.add(i*.044, .12, f, .34, pan=.42*(-1)**i, fm=.87)
    c.add(i*.044, .04, 5080, .54, air=True)
c.save()
c = Clip("quit", .61)
for i, f in enumerate((1568., 1175., 784., 391., 196.)):
    c.add(.04*i, .056, f, .51, .63*f, -.6+i*.3, fm=.86)
    c.add(.04*i, .032, 4000-i*500, .77, 370, .6-i*.3, air=True)
c.impact(.22, 1.05, 72.)
c.save(.08)
c = Clip("zap", .18)
c.add(0, .11, 1220, .52, 132, -.37, .37, fm=.84)
c.add(0, .09, 7300, .83, 940, air=True)
c.add(.016, .12, 309, .49, 110)
c.save(.09)
c = Clip("scan", .48)
for i in range(3):
    c.add(.091*i, .23, 989, .4/(1+i*.51), 1378, -.62+.62*i, attack=.006)
c.add(0, .3, 1100, .33, 5500, -.68, .68, .027, air=True)
c.save()
c = Clip("deploy", .69)
c.add(0, .28, 5400, .76, 480, .61, -.56, .24, .48, air=True)
c.add(.039, .25, 998, .25, 127, -.5, .5, .11, .36, fm=.6)
c.impact(.29, 1.07, 62)
c.add(.302, .19, 226, .27, 108, fm=.4)
c.save(.1)

# Night Shift. The existing power attack covers frame zero. Two magnetic
# latches close as the throne forms at .45 s, then its lift settles at 1.15 s.
c = Clip("boot", 2.50)
for side in (-1, 1):
    c.add(.04, .416, 480, .67, 3700, side*.8, side*.12, .395, .28, air=True)
    c.add(.076, .354, 220., .17, 438.5+side*1.5, side*.57, attack=.32, decay=.27)
    at = .434 + side*.015
    c.add(at, .099, 3800, .85, 820, side*.47, air=True)
    for i, partial in enumerate((1., 2.71, 4.32, 6.87)):
        c.add(at, .51, 287.*partial, .24/(1+i*.55), 277.*partial,
              side*.64, attack=.003, decay=4., fm=.37)

c.impact(.448, 1.08, 55.)
c.add(.455, .74, 117., .43, 55., attack=.03, fm=.33)
c.add(.455, .74, 234., .31, 110., attack=.04, fm=.47)
# A whirring rotor climbs a fifth. Its harmonics peel outward in stereo
# as the chair rises. The brightness grows but leaves space for the voices.
for i in range(round(.73*RATE)):
    t = i/RATE
    u = t/.73
    phase = tau*(73.415*t + (110.-73.415)*t*u*u/3.)
    spin = tau*(11.+7.*u)*t
    env = min(1., t/.09, (1.-u)*12.)*(.28+.72*u)
    rotor = (.50*sin(phase) + .29*sin(2.*phase+.65*sin(spin))
             + .19*sin(3.*phase+.92*sin(spin)) + .14*sin(6.*phase))
    for channel, side in zip(c.lr, (-1, 1)):
        ring = .067*sin(phase*(10.+side*.026)+1.1*sin(spin*1.5))
        channel[round(.45*RATE)+i] += env*(rotor+ring)*(.86+.14*sin(spin+side))
for i, f in enumerate((220., 293.66, 440., 587.33, 880., 1174.66)):
    at = .525+i*.088
    c.add(at, .35, f*.967, .19, f, (-1)**i*.63, attack=.014, fm=.34)
    c.add(at+.013, .24, f*2.005, .055, pan=(-1)**(i+1)*.58, attack=.013)

# A synthetic choir moves from a suspended A to a broad D major chord.
# Crossfade the harmonics of a rounded "oo" into an open "ah". Subtle
# independent vibrato, staggered breaths and detuning keep the voices apart.
def choir(at, life, notes, volume):
    for j, hz in enumerate(notes):
        # Two vowel formants plus a soft fundamental for each voice.
        partials = []
        for n in range(1, 12):
            f = hz*n
            if f > 3400: break
            low = .42/n + .52*exp(-((f-377)/176)**2) + .23*exp(-((f-890)/222)**2)
            high = .40/n + .66*exp(-((f-745)/188)**2) + .40*exp(-((f-1160)/247)**2)
            edge = .07*exp(-((f-2620)/361)**2)
            partials.append((n, low, high+edge-low))
        for side in (-1, 1):
            base = round((at+c.rng.uniform(0., .035))*RATE)
            dt = tau*hz*(1.+side*c.rng.uniform(.0018, .005))/RATE
            vib = tau*c.rng.uniform(4.4, 5.8)
            phase = c.rng.uniform(0., tau)
            pan = side*c.rng.uniform(.45, .83)
            left, right = sqrt(1.-pan), sqrt(1.+pan)
            for i in range(min(c.n-base, round(life*RATE))):
                t = i/RATE
                u = t/life
                phase += dt*(1. + .004*sin(vib*t+j) - .034*exp(-t*25.))
                vowel = min(1., 3.*u)
                sample = 0.
                for n, low, change in partials:
                    sample += (low + vowel*change)*sin(n*phase)
                sample *= volume*min(1., 6.*u)*(1.-u)**1.12
                c.lr[0][base+i] += sample*left
                c.lr[1][base+i] += sample*right

choir(.465, .80, (110., 164.81, 220., 293.66), .083)
c.add(.481, .69, 780., .78, 3850., -.58, .63, .62, .22, air=True)
c.impact(1.148, 1.0, 73.415)
for i, f in enumerate((73.415, 146.83, 220., 293.66)):
    c.add(1.158, 1.19, f*1.024, .49/(1.+i*.46), f, attack=.057, decay=1.68, fm=.36)
choir(1.089, 1.374, (146.83, 220., 293.66, 369.99, 440., 587.33), .114)
for i, f in enumerate((880., 1108.73, 1174.66, 1760.)):
    c.add(1.17+.072*i, .82, f, .132/(1.+i*.41), pan=(-1)**i*.63, attack=.009)
c.save(.22, .59)
c = Clip("complete", .83)
for i, f in enumerate((880, 659.25, 1174.66)):
    c.add(i*.081, .43, f, .34, pan=.31*(i-1), attack=.003, fm=.16)
    c.add(i*.081, .49, f/2, .22, pan=-.23*(i-1), attack=.002)
c.add(.22, .096, 328, .5, 113, fm=.6)
c.save(.18)
