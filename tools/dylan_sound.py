"""Synthesize Dylan's kinetic effects using only the Python standard library."""
import array
import math
from pathlib import Path
import random
import wave

root = Path(__file__).resolve().parents[1] / "game" / "sound"
rate = 24000
randomizer = random.Random(73411)


def render(name, duration, layers, loop=False):
    samples = [0.] * round(rate * duration)
    for offset, seconds, gain, frequency, end, shape, attack in layers:
        phase = low = high = 0.
        for j in range(round(rate * seconds)):
            t = j / rate
            u = t / seconds
            hertz = end + (frequency - end) * (1. - u)**3
            env = min(1, t / attack) * (1. - u)**1.8
            if shape == "tone":
                phase += math.tau * hertz / rate
                wavelet = math.sin(phase) + .17 * math.sin(phase * 2.013)
            else:
                low += (randomizer.uniform(-1, 1) - low) * (1 - math.exp(-math.tau*hertz/rate))
                high += (low-high) * (1 - math.exp(-math.tau*hertz*.22/rate))
                wavelet = (low-high) * (4200/hertz)**.44
                if shape == "gust":
                    env = .82 + .12*math.sin(u*math.tau*3) + .06*math.sin(u*math.tau*7)
            samples[(round(offset*rate)+j) % len(samples)] += gain * env * wavelet
    if loop:
        # Overlap the first 50 ms with the tail to avoid a DC step on wrap.
        n = rate // 20
        for i in range(n):
            samples[i] = samples[i] * (i/n) + samples[-n+i] * (1-i/n)
        samples = samples[:-n]
    with wave.open(str(root / (name+".wav")), "wb") as out:
        out.setparams((1, 2, rate, 0, "NONE", ""))
        out.writeframes(array.array("h", (round(31000*math.tanh(x)) for x in samples)).tobytes())


render("silk_cast", .27, [
    (0,.12,.97,5100,970,"noise",.003),(.006,.093,.42,1600,312,"tone",.002),
    (.026,.16,.33,335,115,"tone",.009),(.04,.22,.39,920,8400,"noise",.026)])
render("silk_set", .23, [
    (0,.043,.96,6300,900,"noise",.002),(.003,.18,.51,388,246,"tone",.001),
    (.007,.22,.24,704,498,"tone",.002),(.005,.082,.31,173,128,"tone",.004)])
render("silk_exit", .31, [
    (0,.22,.43,370,780,"tone",.013),(.003,.29,.58,5400,1500,"noise",.024),
    (.029,.12,.18,920,1520,"tone",.021)])
render("silk_pull", .41, [
    (0,.34,.2,148,261,"tone",.079),(.021,.37,.25,1980,4500,"noise",.10),
    (.073,.24,.12,286,508,"tone",.055)])
render("slipstream", 2.05, [(0,2.05,.50,625,625,"gust",.01),(0,2.05,.18,3840,3840,"gust",.01)], True)
render("drive_up", .36, [(0,.34,.95,340,7000,"noise",.131),(.04,.16,.28,102,415,"tone",.08)])
render("launch_pop", .48, [
    (0,.18,.94,131,57,"tone",.002),(0,.15,1.2,4200,600,"noise",.002),
    (.013,.31,.5,87,61,"tone",.006),(.04,.42,.59,1400,7100,"noise",.105),
    (.037,.34,.23,232,733,"tone",.053)])
render("drop_air", .45, [(.015,.41,.83,4100,740,"noise",.153),(0,.34,.39,412,62,"tone",.048)])
render("drop_hit", .74, [
    (0,.26,1.21,138,47,"tone",.002),(.04,.67,.41,75,41,"tone",.012),
    (0,.25,1.09,2500,355,"noise",.005),(.012,.57,.69,930,230,"noise",.022),
    *[(d,.075,.39,6100,821,"noise",.001) for d in (.055,.115,.149,.198,.27,.32)]])
render("street_land", .27, [(0,.12,.44,148,60,"tone",.003),(0,.21,.82,925,610,"noise",.003),(.056,.18,.45,2000,530,"noise",.014)])
