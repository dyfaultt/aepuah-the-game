"""Generate the outhouse sounds with Python 3. Pass a directory to audition them elsewhere."""
from array import array
from cmath import rect
from math import exp, pi, sin, sqrt, tanh, tau
from pathlib import Path
from random import Random
import sys
import wave

RATE = 24000


def track(seconds):
    return [0.] * round(seconds * RATE)


def bend(t, keys):
    for (a, x), (b, y) in zip(keys, keys[1:]):
        if t <= b:
            u = max(0., (t - a) / (b - a))
            return x + (y - x) * u*u*(3 - 2*u)
    return keys[-1][1]


class Band:
    """Damped resonance excited by airflow or water, with a moving center frequency."""
    def __init__(self, width):
        self.r = exp(-pi * width / RATE)
        self.gain = sqrt(1 - self.r**2)
        self.state = 0j

    def __call__(self, noise, hz):
        self.state = self.state * rect(self.r, tau*hz/RATE) + noise*self.gain
        return self.state.imag


def ring(out, start, hz, level, decay, sweep=0.):
    # The initial frequency relaxes toward hz over the first few milliseconds.
    i = round(start * RATE)
    for n in range(min(len(out) - i, round(8 * RATE / decay))):
        t = n / RATE
        phase = tau * (hz*t + sweep*(1 - exp(-90*t))/90)
        out[i+n] += level * sin(phase) * exp(-decay*t)


def door():
    out = track(.32)
    rng = Random(6139)
    panel, click = Band(650), Band(3400)
    # A hollow plastic panel, its frame, then the bolt bouncing in the catch.
    for at, gain in ((.023,1.), (.038,.49), (.078,.24)):
        for hz, level, decay in ((109,.78,19), (191,.44,31), (284,.32,42),
                                  (448,.24,49), (797,.2,59), (1282,.12,75)):
            ring(out, at, hz, level*gain, decay, hz*.28)
    for at, gain in ((.023,.89), (.032,.44), (.071,.84), (.087,.37), (.123,.27), (.166,.49), (.179,.32), (.212,.18)):
        for hz, level, decay in ((1253,.19,57), (2417,.16,36), (3973,.14,51), (5261,.06,85)):
            ring(out, at, hz*rng.uniform(.96,1.04), gain*level, decay)
        start = round(at * RATE)
        for n in range(1200):
            noise = rng.uniform(-1, 1)
            out[start+n] += gain * (1.4*click(noise, 4200) + 1.16*panel(noise, 950)) * exp(-n/166)
    for i in range(1800):
        u = i/1800
        out[i] += 1.8 * u * (1-u)**2 * panel(rng.uniform(-1,1), 1720-1380*u)
    return out


def toot():
    out = track(.42)
    rng = Random(1830)
    puff, hiss = Band(440), Band(1410)
    # Successive bursts tighten and speed up. Vary the seal on every flutter.
    for start, length, lo, hi, level in ((0,.086,44,37,.97), (.133,.05,47,61,.83),
                                         (.216,.177,55,138,1.)):
        t = 0.
        while t < length:
            pitch = (lo + (hi-lo)*(t/length)**1.5) * rng.uniform(.84,1.16)
            width = rng.uniform(.72,1.05) / pitch
            gain = level * rng.uniform(.72,1.14)
            i = round((start+t) * RATE)
            for n in range(round(width * RATE)):
                s = n / RATE
                u = s / width
                phase = tau * ((65 + pitch*.74)*s + .48*(1-exp(-385*s)))
                pressure = (1-exp(-2700*s)) * (1-u)**1.6
                noise = rng.uniform(-1,1)
                flutter = sin(phase) + .42*sin(phase*1.99) + .17*sin(phase*2.77)
                air = .64*puff(noise, 386 + pitch*2) + .39*hiss(noise, 1550)
                out[i+n] += gain*pressure * (flutter + air)
            t += 1./pitch
    return out


def squeak():
    out = track(.50)
    rng = Random(718)
    air, rubber = Band(1950), Band(384)
    pitch = [(0,146),(.052,205),(.112,186),(.158,556),(.241,515),(.289,247),(.369,127),(.431,145),(.49,80)]
    pressure = [(0,0),(.033,.55),(.119,.58),(.165,.39),(.26,.4),(.364,.74),(.418,.37),(.482,0)]
    phase = 0.
    for i in range(len(out)):
        t = i / RATE
        noise = rng.uniform(-1,1)
        wobble = sin(tau*(13*t + 4*t*t)) + .42*sin(tau*32*t)
        hz = bend(t, pitch) * (1 + .037*wobble + .076*noise)
        phase += tau * hz/RATE
        # A stretched seal vibrates, then breaks into a low, unsteady groan.
        strain = sin(phase + .56*sin(phase)) + .27*sin(2*phase) + .15*sin(3*phase)
        strain += (.04 + t)*sin(.5*phase) + .23*wobble*sin(phase)
        vent = .33*rubber(noise, hz*2.) + .38*air(noise, 2400)
        out[i] = bend(t, pressure) * (strain + vent)
    return out


def flush():
    out = track(1.1)
    rng = Random(407)
    pipe, foam, spray = Band(145), Band(817), Band(3150)
    water = [(0,0),(.045,.47),(.136,.85),(.29,.84),(.444,1),(.565,.81),
             (.695,.41),(.816,.36),(.927,.16),(1.08,0)]
    for i in range(len(out)):
        t = i / RATE
        swirl = sin(tau*(1.55*t + 2.68*t*t))
        noise = rng.uniform(-1,1)
        basin = pipe(noise, 255 - 120*t + 37*swirl)
        rush = foam(noise, 1270 - 676*t + 251*swirl)
        mist = spray(noise, 3940 - 975*t)
        out[i] = bend(t, water) * (.79*basin + .55*rush + .39*mist)
    # Small bright bubbles give way to the last few large gulps of air.
    for _ in range(203):
        t = rng.uniform(.015, .96)
        hz = rng.uniform(440, 3030) * (1 - .55*t)
        ring(out, t, hz, rng.uniform(.04,.23), 43 + hz*.08, -hz*.37)
    for at, hz, level in ((.55,526,.43), (.593,392,.51), (.627,302,.43), (.713,447,.46),
                          (.772,338,.55), (.853,196,.73), (.893,273,.49), (.989,383,.43)):
        ring(out, at, hz, level, 31, -hz*.57)
        ring(out, at, hz*1.86, level*.3, 68, -hz*.71)
    return out


def write(path, dry, drive):
    samples = array('h')
    dc = 0.
    for i, x in enumerate(dry):
        # Close reflections from the cubicle walls.
        for delay, level in ((179,.145), (292,-.107), (516,.068)):
            if i >= delay:
                x += level*dry[i-delay]
        fade = min(1., i/15, (len(dry)-1-i)/352)
        dc += .006 * (x - dc)
        samples.append(round(29800 * tanh((x-dc)*drive) * fade))
    if sys.byteorder != 'little':
        samples.byteswap()
    with wave.open(str(path), 'wb') as stream:
        stream.setparams((1, 2, RATE, 0, 'NONE', ''))
        stream.writeframes(samples.tobytes())


if __name__ == '__main__':
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1] / 'game/sound'
    for source, drive in ((door,1.08), (toot,1.), (squeak,.61), (flush,.78)):
        write(root / ('outhouse_' + source.__name__ + '.wav'), source(), drive)
