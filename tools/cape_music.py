"""Render two original, looping cape themes plus the eye-beam sound.
Run with the system Python. No sample libraries or extra packages needed.
"""
from array import array
from math import cos, exp, sin, tanh, tau
from pathlib import Path
from random import Random
import wave


OUT = Path(__file__).resolve().parents[1] / "game" / "sound"
RATE = 24000


class Score:
    def __init__(self, tempo, beats=32):
        self.beat = 60 / tempo
        self.samples = [0.0] * round(beats * self.beat * RATE)
        self.random = Random(27)

    def voice(self, start, duration, key, level, patch):
        hz = 440 * 2 ** ((key - 69) / 12)
        length = round(duration * self.beat * RATE)
        first = round(start * self.beat * RATE)
        step = tau * hz / RATE
        phase = low = 0.0
        for j in range(length):
            t = j / RATE
            u = j / length
            phase += step
            if patch == "horn":
                # A short pitch scoop, then a sustained soft vibrato.
                p = phase - 0.5 * (1 - exp(-38 * t)) + 0.07 * sin(32 * t)
                tone = (sin(p) + 0.51 * sin(2 * p) + 0.31 * sin(3 * p)
                        + 0.16 * sin(4 * p) + 0.22 * sin(p * 0.993))
                env = min(1, t * 31, (1 - u) * 3.5) * (1 - 0.35 * u)
            elif patch == "swell":
                tone = sin(phase * 0.997) + 0.58 * sin(phase * 1.004) + 0.27 * sin(phase * 2)
                env = min(1, t * 4, (1 - u) * 2)
            elif patch == "pulse":
                tone = sin(phase) + 0.33 * sin(phase * 2) + 0.2 * sin(phase * 3.005)
                env = min(1, t * 120) * (1 - u) ** 2
            elif patch == "bass":
                tone = tanh(1.5 * sin(phase + 0.25 * sin(phase * 2))) + 0.25 * sin(phase * 2.006)
                env = min(1, t * 80, (1 - u) * 3.5) * (1 - 0.5 * u)
            elif patch == "kick":
                tone = sin(phase + 25 * (1 - exp(-39 * t)))
                env = min(1, t * 400) * (1 - u) ** 3
            elif patch == "beam":
                p = phase + 8 * (1 - cos(8 * t)) + 43 * (1 - exp(-36 * t))
                tone = tanh(1.7 * sin(p + 1.3 * sin(2.07 * p))) + 0.23 * self.random.uniform(-1, 1)
                env = min(1, t * 80, (1 - u) * 10) * (0.7 + 0.25 * sin(68 * t))
            else:
                n = self.random.uniform(-1, 1)
                low = low * 0.84 + n * 0.16
                tone = (low * 3 + 0.3 * n + sin(phase) * exp(-35 * t)) if patch == "snare" else n - low
                env = min(1, t * 530) * (1 - u) ** 3
            self.samples[(first + j) % len(self.samples)] += level * env * tone

    def write(self, name, echo=True):
        # Feed late notes back into the start of the loop.
        tail = self.samples[:]
        for delay, gain in [(0.74, 0.115), (1.49, 0.063), (2.23, 0.041)] if echo else []:
            shift = round(delay * self.beat * RATE)
            for i in range(len(tail)):
                self.samples[i] += gain * tail[i - shift]
        with wave.open(str(OUT / (name + ".wav")), "wb") as out:
            out.setparams((1, 2, RATE, 0, "NONE", ""))
            out.writeframes(array("h", (round(31000 * tanh(x)) for x in self.samples)).tobytes())


def updraft():
    score = Score(128)
    chords = [(38, 42, 45, 52), (33, 40, 45, 47), (35, 42, 47, 50), (31, 38, 43, 47),
              (40, 43, 47, 54), (35, 42, 47, 50), (31, 38, 43, 47), (33, 40, 45, 49)]
    for bar, chord in enumerate(chords):
        at = bar * 4
        for n in chord:
            score.voice(at, 4.55, n + 12, 0.052, "swell")
        for t in (0, 1.5, 2.5, 3.5):
            score.voice(at + t, 0.82, chord[0] + (12 if t == 2.5 else 0), 0.26, "bass")
        for j, index in enumerate((0, 2, 1, 3, 2, 1, 2, 3)):
            score.voice(at + 0.5 * j, 0.64, chord[index] + 24, 0.14, "pulse")
        for beat in (0, 1.5, 2):
            score.voice(at + beat, 0.66, 30, 0.66, "kick")
        score.voice(at + 3, 0.52, 52, 0.37, "snare")
        if bar in (3, 7):
            for beat in (3.5, 3.75):
                score.voice(at + beat, 0.24, 55, 0.24, "snare")
        for j in range(4):
            score.voice(at + j + 0.5, 0.20, 70, 0.13, "hat")
    for at, length, n in [(0, 1.45, 66), (1.5, 0.55, 69), (2, 2, 76), (4, 2.7, 73),
                          (6.5, 0.5, 71), (7, 0.8, 69), (8, 1.25, 66), (9.5, 0.53, 69),
                          (10, 1.65, 74), (12, 3.25, 71), (15, 0.9, 69), (16, 1.47, 67),
                          (17.5, 0.55, 71), (18, 1.87, 76), (20, 3.1, 78), (23, 0.73, 74),
                          (24, 1.5, 71), (25.5, 0.5, 69), (26, 1.5, 67), (28, 1.7, 64),
                          (30, 1.5, 69), (31.5, 0.47, 64)]:
        score.voice(at, length, n, 0.18, "horn")
        score.voice(at + 0.014, length, n - 12, 0.11, "horn")
    score.write("updraft")


def redline():
    score = Score(108)
    for bar, root in enumerate((29, 29, 30, 25, 29, 32, 30, 24)):
        at = bar * 4
        for n in (root + 12, root + 19, root + 24):
            score.voice(at, 4.65, n, 0.091, "swell")
        for beat in (0, 0.75, 1.5, 2, 3.25):
            score.voice(at + beat, 0.88, root, 0.31, "bass")
        for j in range(8):
            score.voice(at + 0.5 * j, 0.165, 70, 0.17 if j % 3 == 0 else 0.09, "hat")
            score.voice(at + 0.5 * j, 0.52, root + (31 if j % 3 == 0 else 24), 0.15, "pulse")
        for beat in (0, 1.5, 2.75):
            score.voice(at + beat, 0.66, 28, 0.64, "kick")
        for beat in (2, 3.75):
            score.voice(at + beat, 0.38, 48, 0.36 if beat == 2 else 0.2, "snare")
    for at, length, n in [(0, 3.7, 65), (4, 2.3, 66), (6.5, 1.1, 65), (8, 3.8, 60),
                          (12, 3.75, 61), (16, 3.65, 65), (20, 1.7, 68), (22, 1.83, 66),
                          (24, 3.35, 65), (27.5, 0.45, 63), (28, 3.5, 64)]:
        score.voice(at, length, n, 0.145, "horn")
        score.voice(at + 0.23, length, n + 7, 0.068, "swell")
    score.write("redline")


if __name__ == "__main__":
    updraft()
    redline()
    sfx = Score(60, 1.4)
    sfx.voice(0, 1.4, 49, 0.48, "beam")
    sfx.write("laser", echo=False)
