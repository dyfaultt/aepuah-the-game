"""Render Iggy's three one-shot cues with the Python standard library."""
from array import array
from math import cos, exp, sin, sqrt, tanh, tau
from pathlib import Path
import random
import sys
import wave

root = Path(__file__).resolve().parents[1] / "game" / "sound"
rate = 24000
rng = random.Random(3751)


def render(name, seconds, voice):
    count = round(seconds * rate)
    track = array("h")
    for i in range(count):
        fade = min(1., (count - 1 - i) / (.006 * rate))
        track.append(round(31000 * tanh(voice(i / rate) * fade)))
    if sys.byteorder != "little":
        track.byteswap()
    with wave.open(str(root / (name + ".wav")), "wb") as out:
        out.setparams((1, 2, rate, 0, "NONE", ""))
        out.writeframes(track.tobytes())


def band(width):
    """Wind through a moving resonance. Width controls how tonal it sounds."""
    decay = exp(-tau * width / rate)
    gain = sqrt(6 * (1 - decay * decay))
    state = 0j

    def sample(hz):
        nonlocal state
        angle = tau * hz / rate
        state = state * decay * complex(cos(angle), sin(angle)) + rng.uniform(-1, 1)
        return state.imag * gain

    return sample


def heel(t):
    # Short, slightly staggered impacts of two hard soles, with a hollow
    # knock under the brighter contact. Leave air between the three beats.
    sound = 0.
    for delay, pitch in ((0., 1.), (.0024, .91)):
        x = t - delay
        if x < 0.:
            continue
        phase = tau * x * pitch
        snap = .84 * rng.uniform(-1, 1) * exp(-x * 285)
        knock = .52 * sin(phase * 473) * exp(-x * 88)
        tick = .38 * sin(phase * 1378) * exp(-x * 75)
        ring = .19 * sin(phase * 2590) * exp(-x * 43)
        sound += min(1., x / .00035) * (snap + knock + tick + ring)
    return sound


rumble, gust, whistle, spray = band(62), band(236), band(24), band(910)


def twister(t):
    u = t / 1.45
    # Faster passes around the listener raise the whistle and open the hiss.
    phase = tau * (1.43 * t + 1.2 * t * t)
    rush = .5 + .5 * sin(phase)
    body = .15 * rumble(109 + 92 * u)
    wind = (.054 + .12 * rush) * gust(315 + 520 * u + 210 * rush)
    howl = .053 * whistle(390 + 510 * u + 106 * cos(phase))
    air = (.021 + .082 * rush ** 2) * spray(1740 + 1780 * u)
    swell = min(1., t / .085, (1.45 - t) / .041) * (.43 + .78 * u)
    return swell * (body + wind + howl + air)


crack, blast, wake = band(1450), band(134), band(470)


def launch(t):
    # A sharp burst, a falling bass note and the rush of the target receding.
    phase = tau * (53 * t + 6.4 * (1 - exp(-21 * t)))
    boom = (1.16 * sin(phase) + .37 * sin(2.03 * phase)) * exp(-7.5 * t)
    snap = .54 * crack(4020) * exp(-45 * t)
    thump = .45 * blast(162 + 302 * exp(-24 * t)) * exp(-8 * t)
    tail = .23 * wake(690 + 2360 * exp(-5 * t)) * min(1., t / .12) * exp(-4.9 * t)
    return min(1., t / .0014) * (boom + snap + thump + tail)


render("heel_click", .115, heel)
render("twister", 1.45, twister)
render("twister_pop", .79, launch)
