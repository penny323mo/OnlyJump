"""Synthesize the original, short OnlyJump motion and postal cues offline."""

from math import exp, sin, tau
from pathlib import Path
import random
import struct
import wave


RATE = 22050
DESTINATION = Path(__file__).resolve().parents[1] / "audio"


def render(name, seconds, generator):
    # Two one-pole filters share a seed so the jump air and sole are related.
    rand = random.Random(1977)
    low = bright = 0.
    samples = []
    for n in range(round(seconds * RATE)):
        t = n / RATE
        white = rand.uniform(-1, 1)
        low += .043 * (white - low)
        bright += .44 * (white - bright)
        fade = min(1, t / .002, (seconds - t) / .021)
        samples.append(fade * generator(t, low, bright - low))
    gain = .61 * 32767 / max(map(abs, samples))
    with wave.open(str(DESTINATION / f"{name}.wav"), "wb") as out:
        out.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        out.writeframes(struct.pack(f"<{len(samples)}h", *(round(gain * v) for v in samples)))


def strike(t, pitch, decay):
    if t <= 0:
        return 0
    return min(1, t * 400) * exp(-t / decay) * sin(tau * pitch * t)


def arc(t, start, end):
    if not start < t < end:
        return 0
    return sin(.5 * tau * (t - start) / (end - start)) ** 2


def push(t, air, grit, sprint):
    duration = .28 if sprint else .20
    sole = sin(tau * (86 * t + 2.7 * (1 - exp(-t * 44)))) * exp(-t * 35)
    fabric = grit * (.76 * exp(-t * 84) + .17 * arc(t, .008, .082))
    toe = strike(t-.019, 196 if sprint else 237, .032) * .39
    wind = arc(t, .006, duration) * (air * 1.04 + grit * .08)
    snap = strike(t-.035, 395, .022) * .11
    if sprint:
        return sole + fabric + toe + snap + wind * 1.54 + grit * .24 * arc(t, .062, .16)
    return .85 * sole + fabric + toe + wind


def brass(t, pitch):
    return (strike(t, pitch, .082) + .31 * strike(t, pitch * 2.018, .045)
            + .18 * strike(t, pitch * 3.103, .029))


def stamp(t, air, grit):
    return brass(t, 783.99) + .44 * grit * exp(-t * 180)


def groove(t, air, grit):
    kick = sin(tau * (56 * t + 3 * (1 - exp(-t * 34)))) * exp(-t * 36)
    bass = .62 * strike(t, 146.83, .126) + .25 * strike(t, 293.66, .065)
    return kick + bass + grit * (.32 * exp(-t * 62) + .30 * arc(t, .175, .238))


def twin_motors(t, air, grit):
    # Approach from behind, lift the throttle and pass either side.
    value = 0.
    for offset, hz in ((0., 134), (.11, 162)):
        u = t - offset
        if u <= 0:
            continue
        phase = tau * (hz * u + 152 * u**2 - 184 * u**3)
        motor = sin(phase) + .36 * sin(phase * 2) + .16 * sin(phase * 4)
        value += arc(u, 0, .692) * (.53 * motor + .63 * air + .059 * grit)
    return value


def whale(t, air, grit):
    key = sum(.35 * strike(t - i * .058, 1175 + i * 132, .024) for i in range(3))
    phase = tau * (237 * t + 138 * t**2 - 58 * t**3) + .52 * sin(31 * t)
    call = .6 * sin(phase) + .25 * sin(phase * 2) + .23 * sin(phase * 1.5)
    return key + arc(t, .081, 1.24) * (call + .39 * air) + .18 * grit * arc(t, .98, 1.3)


def ferry(t, air, grit):
    value = 0.
    for begin, end, hz in ((0., .23, 329.63), (.20, .68, 440.)):
        phase = tau * hz * t + .08 * sin(tau * 6 * t)
        value += arc(t, begin, end) * (sin(phase) + .39 * sin(phase * 2) + .31 * sin(phase * 1.5) + .29 * air)
    return value


def ticket(t, air, grit):
    return (brass(t, 659.25) + brass(t-.072, 880.) + brass(t-.138, 987.77)
            + .65 * brass(t-.218, 1318.51) + .2 * grit * exp(-t * 80))


def shutter(t, air, grit):
    # Spring release, two curtains, then the little rubber print rollers.
    click = 0.
    for at, pitch, gain in ((0., 920, .64), (.037, 316, 1.), (.128, 482, .78)):
        d = t - at
        click += gain * (strike(d, pitch, .019) + .45 * strike(d, pitch*2.83, .011)
                         + 2.4 * grit * arc(d, 0., .022))
    feed = arc(t, .16, .57) * (.14*sin(tau*(368*t - 97*t*t)) + .44*air + .23*grit)
    return click + feed + .24*strike(t - .522, 680, .027)


def tick(t, air, grit):
    return strike(t, 780, .018) + .51 * strike(t, 1344, .012) + .67 * grit * exp(-t * 155)


def pluck(t, hz, decay):
    if t < 0:
        return 0.
    # A struck string loses its higher, slightly sharp partials first.
    return (strike(t, hz, decay) + .46 * strike(t, hz*2.003, decay*.6)
            + .16 * strike(t, hz*4.027, decay*.35)
            + .09 * strike(t, hz*5.084, decay*.23))


def drum(t, hz):
    if t < 0:
        return 0.
    skin = sin(tau*(hz*t + 2.7*(1-exp(-46*t))))
    return min(1., t*750)*exp(-14*t)*skin + .46*strike(t, 1.57*hz, .053)


def crane(t, air, grit):
    # The second wing answers the first with the upper fifth.
    wings = arc(t, 0, .172) + .77*arc(t, .22, .448)
    phase = tau*(587.33*t + .8*exp(-t*25)) + .063*sin(35*t)
    answer = tau*(880*t + .09*sin(t*14))
    return ((air*1.4 + .48*grit)*wings
            + .48*arc(t, .022, .29)*(sin(phase)+.18*sin(2*phase))
            + .36*arc(t, .176, .565)*(sin(answer)+.14*sin(2*answer)))


def carp(t, air, grit):
    splash = arc(t, 0, .21) + .64*arc(t, .16, .47)
    droplets = 0.
    for onset, root in ((.055, 420), (.12, 680), (.244, 607), (.298, 815)):
        u = t-onset
        droplets += arc(u, 0., .104) * sin(tau*(root*u+1070*u*u))
    return ((1.58*air+.25*grit)*splash + .27*droplets
            + .7*pluck(t-.02, 293.66, .11) + .64*pluck(t-.192, 440., .126))


def dragon(t, air, grit):
    gong = sum(strike(t-.26, f, .14) for f in (587., 598., 851., 1288.))
    return (drum(t, 124.) + .58*drum(t-.165, 153.) + .84*drum(t-.25, 109.)
            + .115*gong + .41*grit*arc(t, .237, .354))


# Each pair makes one bar at 120 BPM. The bass asks the same question
# throughout. Extra offbeats and an ascending answer signal the last roofs.
FIGURES = (
    ((0, 146.83, 1.), (.50, 220., .61)),
    ((0, 196., .93), (.375, 220., .58), (.75, 293.66, .48)),
    ((0, 146.83, 1.), (.25, 293.66, .46), (.5, 220., .74), (.75, 349.23, .53)),
    ((0, 196., 1.), (.25, 329.63, .51), (.5, 220., .76), (.625, 293.66, .43), (.75, 440., .56)),
    ((0, 146.83, 1.), (.125, 293.66, .5), (.25, 440., .63),
     (.5, 220., .85), (.625, 349.23, .56), (.75, 523.25, .56)),
    ((0, 196., 1.), (.125, 329.63, .47), (.25, 440., .56),
     (.375, 523.25, .52), (.5, 293.66, .81), (.75, 587.33, .67)),
)


def crossing(t, air, grit, part):
    layer = part//2
    tone = sum(gain*pluck(t-at, hz, .124 if at==0 else .071)
               for at, hz, gain in FIGURES[part])
    tickle = sum(arc(t, i-.003, i+.045) for i in (.25, .75))
    pulse = .67*drum(t, 79.) + .35*drum(t-.50, 119.)
    if layer:
        pulse += .22*drum(t-.742, 179.) + (.28*grit + .35*air)*tickle
    if layer==2:
        pulse += .21*strike(t-.5, 1320., .04) + .16*drum(t-.375, 161.)
    return .91*tone + pulse


def dock_chime(t, air, grit, ending):
    """Answer the launch horn without drowning the last footstep."""
    # The same low D marks a safe arrival, including a missed departure.
    u = t - .048
    landing = .48 * drum(u, 108.) + .59 * pluck(u, 293.66, .19)
    if ending == "late":
        # A receding horn and a soft open chord. No game-over alarm.
        horn = arc(u, .068, .72) * (
            .45 * sin(tau * (335*u - 10*u*u)) + .14 * sin(tau * (670*u - 20*u*u)) + .27*air)
        return (landing + horn + .81 * pluck(u-.042, 587.33, .23)
                + .75 * pluck(u-.245, 440., .24) + .56 * pluck(u-.435, 369.99, .20)
                + .43 * pluck(u-.459, 293.66, .28))
    # Two short replies to the brass bell precede a full flag flourish.
    beat = (.67 * brass(u-.055, 659.26) + .91 * brass(u-.167, 880.)
            + .40 * drum(u-.169, 144.) + .51 * pluck(u-.18, 440., .21))
    if ending == "aboard":
        return (landing + beat + .63 * pluck(u-.298, 587.33, .225)
                + .74 * pluck(u-.33, 1174.66, .162) + .27 * pluck(u-.32, 739.99, .195))
    roll = sum(drum(u-s, 134.+s*68.) for s in (.268, .366, .469))
    flags = sum(g * pluck(u-at, hz, .165) for at, hz, g in (
        (.25, 987.77, .67), (.327, 1174.66, .75), (.414, 1479.98, .70),
        (.505, 1760., .64), (.513, 880., .46), (.521, 587.33, .63)))
    return landing + beat + .41 * roll + flags + .29 * grit * arc(u, .37, .52)


if __name__ == "__main__":
    render("push", .215, lambda *a: push(*a, False))
    render("push-fast", .298, lambda *a: push(*a, True))
    render("stamp", .214, stamp)
    render("groove", .378, groove)
    render("race", .842, twin_motors)
    render("whale", 1.32, whale)
    render("ferry", .701, ferry)
    render("ticket", .50, ticket)
    render("shutter", .63, shutter)
    render("tick", .113, tick)
    render("crane", .58, crane)
    render("carp", .608, carp)
    render("dragon", .68, dragon)
    for part in range(len(FIGURES)):
        render(f"crossing-{part}", .974, lambda *a: crossing(*a, part))
    for ending, seconds in (("aboard", 1.02), ("gold", 1.22), ("late", 1.28)):
        render(f"dock-{ending}", seconds, lambda *a: dock_chime(*a, ending))
