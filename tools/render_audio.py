"""Render original loopable scores and short one-shots during the offline data build."""
from array import array
from functools import lru_cache
from math import exp, pi, sin, tanh, tau
from pathlib import Path
from random import Random
import sys
import wave

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / "audio" / "generated"


def write(name, mix):
    pcm = array("h", (int(30000 * tanh(v)) for v in mix))
    assert len(pcm) and max(pcm) > 400
    if sys.byteorder != "little":
        pcm.byteswap()
    with wave.open(str(OUT / (name + ".wav")), "wb") as dest:
        dest.setparams((1, 2, RATE, len(pcm), "NONE", "PCM"))
        dest.writeframes(pcm.tobytes())


@lru_cache(maxsize=512)
def voice(note, length, instrument):
    freq = 440 * 2 ** ((note - 69) / 12)
    noise = Random(704 + note)
    data = array("f")
    prev = 0.0
    for i in range(length):
        t = i / RATE
        x = i / length
        a = tau * freq * t
        if instrument == "kick":
            v = sin(tau * (52*t + 2.5*(1-exp(-52*t)))) * exp(-6*x)
        elif instrument in ("hat", "snare", "air"):
            n = noise.uniform(-1, 1)
            if instrument == "air":
                prev += (n-prev) * (0.08 + x*0.5)
                v = prev * sin(pi*x)**2
            else:
                v = (n-prev) * 0.5 if instrument == "hat" else n*0.65 + 0.32*sin(a)
                prev = n
                v *= exp(-6*x)
        elif instrument == "bass":
            v = (sin(a)+0.27*sin(2*a)+0.1*sin(3*a))*exp(-2*x)
        elif instrument == "pad":
            v = (sin(a)+0.47*sin(a*1.005)+0.25*sin(2*a))*sin(pi*x)**2
        elif instrument == "bell":
            v = (sin(a)+0.35*sin(2.008*a)+0.18*sin(3.98*a))*exp(-4.6*x)
        elif instrument == "reed":
            v = sin(a + 0.55*sin(2*a) + 0.16*sin(31*t)) * sin(pi*x)**0.7
        elif instrument == "zap":
            v = sin(a*(1.55-0.68*x)+0.7*sin(4*a))*exp(-4*x)
        else:
            v = (sin(a)+0.38*sin(a*2)*exp(-5*x)+0.14*sin(a*3))*exp(-3*x)
        data.append(v * min(1, i/(16 if instrument in ("kick","snare","hat","zap") else 95), (length-1-i)/150))
    return data


def add(mix, start, length, note, instrument, gain):
    sound = voice(note, int(length), instrument)
    start = int(start)
    for j, sample in enumerate(sound):
        mix[(start+j) % len(mix)] += sample * gain


# Root, third, fifth and colour tone. Eighth-note motifs answer each other
# across two eight-bar phrases. Reverb tails wrap across the loop seam.
SCORES = {
    "camp": (94, [(48,52,55,59),(45,48,52,55),(41,45,48,52),(43,47,50,57),
                  (40,43,47,50),(45,48,52,55),(41,45,48,55),(43,47,50,53)],
             [[1,-1,2,3,-1,2,0,-1],[2,-1,-1,1,0,-1,1,-1],[-1,0,1,-1,3,2,1,-1],[2,-1,1,-1,0,-1,-1,-1]]),
    "field": (128, [(50,53,57,60),(46,50,53,57),(41,45,48,52),(48,52,55,58),
                    (43,46,50,53),(46,50,53,60),(48,52,55,58),(45,49,52,55)],
              [[0,2,-1,3,2,-1,1,0],[1,-1,2,1,-1,0,2,-1],[2,1,0,-1,3,-1,2,1],[0,-1,1,2,-1,3,-1,-1]]),
    "boss_theme": (148, [(40,43,47,50),(41,45,48,52),(40,43,47,50),(47,51,54,57),
                         (48,52,55,59),(45,48,52,55),(41,45,48,52),(47,51,54,57)],
                   [[0,0,2,-1,3,2,-1,1],[0,-1,0,1,2,-1,3,2],[3,2,3,2,1,-1,0,1],[2,-1,2,1,0,-1,-1,2]])
}


def score(name):
    bpm, chords, motifs = SCORES[name]
    step = round(RATE*30/bpm)
    mix = array("f",[0])* (128*step)
    calm = name == "camp"
    intense = name == "boss_theme"
    for bar in range(16):
        c = chords[bar%8]
        start = bar*8*step
        for note in c:
            add(mix,start,step*9,note+12,"pad",0.057)
        for k, degree in enumerate(motifs[(bar+bar//8)%4]):
            pos = start + k*step + (int(0.09*step) if calm and k%2 else 0)
            if k in ([0,4] if calm else [0,3,4,6]):
                add(mix,pos,step*2,c[2 if k==6 else 0]-12,"bass",0.29)
            if degree>=0:
                note = c[degree]+(24 if calm or bar>=8 else 12)
                lead = "bell" if calm else ("reed" if bar>=8 else "pluck")
                add(mix,pos,step*(2.3 if calm else 1.28),note,lead,0.21)
                add(mix,pos+step*1.5,step*2,note,"pluck",0.055)
            if k%2 or intense:
                add(mix,pos,step*1.6,c[(k+bar)%4]+12,"pluck",0.105)
            if k in ([0,4] if calm else [0,3,4] if not intense else [0,1,3,4,7]):
                add(mix,pos,step,36,"kick",0.14 if calm else 0.41)
            if k in [2,6] or (bar%4==3 and k==7):
                add(mix,pos,step*0.7,53,"snare",0.06 if calm else 0.22)
            if not calm or k%2:
                add(mix,pos,step*0.42,72,"hat",0.085 if k%2 else 0.045)
    write(name,mix)


# Pulse spacing in ms, voice, MIDI pitches.
CUES = {
    "tap":(36,"pluck",[76,83]), "back":(50,"pluck",[76,69]),
    "pickup":(52,"bell",[83,88]), "stone":(68,"bell",[76,83,90,95]),
    "shiny":(91,"bell",[88,95,100,107,100,102,107,112]),
    "recruit":(82,"pluck",[67,71,74,79,83]), "clear":(122,"bell",[60,64,67,72,71,74,79,83,84]),
    "hit":(40,"zap",[53,41]), "combo":(45,"zap",[60,48]),
    "finish":(60,"zap",[58,46,34]), "hurt":(47,"zap",[46,37]),
    "special":(57,"bell",[55,62,67,74,79]), "dodge":(42,"air",[72,85]),
    "perfect":(74,"bell",[76,83,90,95]), "boss":(142,"bass",[40,39,35,28]),
    "start":(83,"pluck",[57,64,69,72,76]), "cook":(86,"pluck",[60,65,69,72,77]),
    "equip":(51,"pluck",[65,72,81]), "defeat":(155,"reed",[67,65,62,57]),
    "switch":(47,"pluck",[67,74,79]), "advantage":(54,"bell",[86,93]),
    "break":(63,"zap",[70,58,46]), "guard":(62,"bass",[50,43]),
    "chest":(89,"bell",[64,71,76,80,88]), "warning":(80,"pluck",[54,60]),
    "trail":(75,"pluck",[69,72,76,81]), "evolution":(91,"bell",[64,68,71,76,80,83,88]),
    "flame":(59,"air",[55,64,76]), "splash":(52,"pluck",[73,81,87,92]),
    "spark":(38,"zap",[88,101,93]), "chime":(60,"bell",[74,81,86]),
    "crush":(55,"kick",[53,42]), "slice":(45,"air",[71,80]), "shade":(64,"reed",[65,60,54])
}


def render():
    OUT.mkdir(exist_ok=True,parents=True)
    for name in SCORES:
        score(name)
    for name,(ms,inst,notes) in CUES.items():
        beat = round(ms*RATE/1000)
        mix = array("f",[0])*(beat*(len(notes)+4))
        for j,note in enumerate(notes):
            add(mix,j*beat,beat*3,note,inst,0.74)
            if name in ("shiny","clear","recruit","evolution","perfect","chest"):
                add(mix,j*beat+beat//2,beat*4,note-12,"pluck",0.31)
        if name in ("hit","finish","combo","hurt","break","crush","boss"):
            add(mix,0,beat*3,41,"kick",0.79)
            add(mix,0,beat*2,57,"snare",0.36)
        if name in ("dodge","special","slice","flame","switch"):
            add(mix,0,len(mix),43,"air",0.58)
        write(name,mix)


if __name__ == "__main__":
    render()
