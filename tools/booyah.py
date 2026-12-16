"""Draw a one-shot arcade 'BOO-YAH!' from a glottal source and five speech resonances."""
import math
from pathlib import Path
import random
import sys
import wave
from array import array

rate = 24000
rng = random.Random(4606)
tau = math.tau
size = int(rate * .48)


def blend(t, keys):
    for (a, x), (b, y) in zip(keys, keys[1:]):
        if t <= b:
            u = max(0, (t - a) / (b - a))
            return x + (y - x) * u*u*(3 - 2*u)
    return keys[-1][1]


def tract(hz, width):
    """Second order resonator. Keep unity gain at zero when changing pitch."""
    r = math.exp(-math.pi * width / rate)
    b = 2 * r * math.cos(tau * hz / rate)
    c = -r*r
    return 1 - b - c, b, c


def shout():
    # Fold vibration through the occluded B, round OO, narrow Y and belted AH.
    b = (195, 864, 2170, 3260, 4300)
    oo = (345, 803, 2300, 3250, 4250)
    y = (283, 2290, 3100, 3760, 4480)
    ah = (860, 1320, 2690, 3530, 4430)
    end = (660, 1170, 2530, 3340, 4250)
    keys = list(zip((0, .019, .048, .121, .167, .181, .234, .308, .431),
                    (b,b,oo,oo,y,y,ah,ah,end)))
    formants = [[(t, vowel[k]) for t, vowel in keys] for k in range(5)]
    pitch = [(0,119),(.030,161),(.075,185),(.143,153),(.172,146),
             (.213,206),(.245,240),(.294,208),(.381,132),(.418,112)]
    volume = [(0,0),(.011,.15),(.018,.14),(.029,.6),(.052,.89),(.111,.8),
              (.152,.44),(.175,.38),(.211,.9),(.234,1),(.289,.93),
              (.373,.66),(.407,.32),(.445,0)]
    raw = []
    prev = [0.]*5
    older = [0.]*5
    cycle = gain = jitter = flow = 0.
    for i in range(size):
        t = i / rate
        if cycle >= 1. or i == 0:
            cycle %= 1.
            gain = rng.uniform(.94, 1.06)
            jitter = rng.uniform(.991, 1.009)
        hz = blend(t, pitch) * jitter
        cycle += hz / rate
        # A smooth opening and a quick cutoff. Differentiate the airflow for radiation.
        if cycle < .43:
            pulse = .5 - .5 * math.cos(math.pi * cycle / .43)
        elif cycle < .59:
            pulse = math.cos(.25*tau * (cycle - .43) / .16)
        else:
            pulse = 0.
        air = rng.uniform(-1,1)
        breath = blend(t, [(0,.003),(.196,.004),(.30,.008),(.38,.019),(.429,.08)])
        value = ((pulse - flow) * gain + air * breath * (.18 + pulse)) * 175 / hz
        flow = pulse
        # Short puff at B release. Increase turbulence through the last H.
        value += .042 * air * math.exp(-abs(t - .021) * 380)
        for k, bandwidth in enumerate((96,112,163,229,308)):
            a,b,c = tract(blend(t, formants[k]), bandwidth)
            value = a * value + b * prev[k] + c * older[k]
            older[k], prev[k] = prev[k], value
        raw.append(value)
    # Keep syllables equally legible as the moving resonances cross harmonics.
    sums = [0.]
    for x in raw:
        sums.append(sums[-1] + x*x)
    samples = []
    for i, x in enumerate(raw):
        rms = math.sqrt((sums[min(i+288, size)] - sums[max(0,i-288)]) / 576)
        samples.append(blend(i / rate, volume) * x / (.005 + rms))
    return samples


def write(file):
    dry = shout()
    samples = array('h')
    for i, x in enumerate(dry):
        t = i / rate
        for d, level in ((.029,.116),(.043,.069),(.053,.042)):
            j = i - round(d * rate)
            if j >= 0:
                x += dry[j] * level
        x += .165 * math.sin(tau*(76*t + 3*(1-math.exp(-42*t)))) * math.exp(-30*t)
        fade = min(1, i/25, (size-1-i)/370)
        samples.append(round(29800 * math.tanh(.69*x) * fade))
    if sys.byteorder != 'little':
        samples.byteswap()
    with wave.open(str(file), 'wb') as stream:
        stream.setparams((1,2,rate,0,'NONE',''))
        stream.writeframes(samples.tobytes())


if __name__ == '__main__':
    write(Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1] / "game/sound/booyah.wav")
