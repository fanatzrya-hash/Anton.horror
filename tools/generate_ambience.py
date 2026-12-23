#!/usr/bin/env python3
"""Generate original loop-safe horror music, house ambience and interaction SFX."""
import math, random, struct, wave
from pathlib import Path

RATE = 22050
DURATION = 40.0
ROOT = Path(__file__).resolve().parents[1] / "Anton-Horror" / "audio"
ROOT.mkdir(parents=True, exist_ok=True)
rng = random.Random(231223)
N = int(RATE * DURATION)

def write_wav(name, left, right=None):
    if right is None:
        right = left
    path = ROOT / name
    with wave.open(str(path), "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(RATE)
        frames = bytearray()
        for a,b in zip(left,right):
            frames += struct.pack("<hh", max(-32767,min(32767,int(a*32767))), max(-32767,min(32767,int(b*32767))))
        w.writeframes(frames)
    print(f"Generated {path} ({path.stat().st_size} bytes)")

# A slow, dissonant original score: bowed-like layered tones, sparse detuned piano
# notes and distant metallic harmonics. No copyrighted melody or sampled material.
music_l=[]; music_r=[]
notes = [(0,55.0),(7.5,58.27),(15.0,51.91),(22.5,61.74),(30.0,55.0),(36.0,49.0)]
for i in range(N):
    t=i/RATE
    fade=min(1.0,t/1.2,(DURATION-t)/1.2)
    slow=0.5+0.5*math.sin(2*math.pi*t/19.0)
    pad=0.0
    for start,f in notes:
        age=t-start
        if 0<=age<9.0:
            env=min(1.0,age/1.8)*math.exp(-max(0,age-5.0)*0.45)
            vibr=1.0+0.0025*math.sin(t*0.42+f)
            pad += env*(0.095*math.sin(2*math.pi*f*vibr*t)+0.048*math.sin(2*math.pi*f*1.498*t+0.3)+0.023*math.sin(2*math.pi*f*2.01*t))
    # Sparse high notes with long decays create an uneasy, music-box-like motif.
    bell=0.0
    for start,f in ((3.0,392.0),(10.5,311.13),(18.0,349.23),(25.5,293.66),(33.0,370.0)):
        age=t-start
        if 0<=age<5.0:
            env=(1-math.exp(-age*12))*math.exp(-age*0.82)
            bell += env*(0.035*math.sin(2*math.pi*f*age)+0.012*math.sin(2*math.pi*f*2.76*age))
    pulse=(0.5+0.5*math.sin(2*math.pi*t/5.7))**5
    sub=0.075*math.sin(2*math.pi*37.0*t+0.3*math.sin(t*.21))
    trem=0.018*math.sin(2*math.pi*73.4*t)*pulse
    v=math.tanh((pad+bell+sub+trem)*1.45)*fade*0.74
    music_l.append(v*(0.96+0.04*math.sin(t*.17)))
    music_r.append(v*(0.96+0.04*math.sin(t*.19+1.2)))
write_wav("horror_music.wav",music_l,music_r)

# House ambience: soft filtered air, low structural resonance, irregular creaks
# and occasional distant knocks. Kept below the score so it does not mask it.
air_l=[]; air_r=[]
lp_l=lp_r=0.0
for i in range(N):
    t=i/RATE
    nl=rng.uniform(-1,1); nr=rng.uniform(-1,1)
    lp_l += .018*(nl-lp_l); lp_r += .018*(nr-lp_r)
    air=0.11*(lp_l+lp_r)+0.028*math.sin(2*math.pi*42.0*t)+0.018*math.sin(2*math.pi*56.0*t+math.sin(t*.13))
    wind=.035*math.sin(2*math.pi*.075*t)*math.sin(2*math.pi*8.2*t)
    creak=0.0
    for start,f in ((6.2,188),(13.8,146),(27.1,212),(35.2,164)):
        age=t-start
        if 0<=age<1.6:
            env=math.sin(math.pi*age/1.6)**1.5
            creak += .035*env*math.sin(2*math.pi*(f+24*math.sin(age*3))*age)
    knock=0.0
    for start in (9.3,23.7,31.4):
        age=t-start
        if 0<=age<.34:
            knock += .055*math.exp(-age*17)*math.sin(2*math.pi*(74+age*95)*age)
    fade=min(1.0,t/.8,(DURATION-t)/.8)
    base=math.tanh((air+wind+creak+knock)*1.7)*fade*.58
    air_l.append(base); air_r.append(base*.93)
write_wav("house_ambience.wav",air_l,air_r)

# Small one-shot cues: low wooden knock and a short, restrained creak.
def sfx(name, seconds, fn):
    count=int(RATE*seconds); a=[]; b=[]
    for i in range(count):
        t=i/RATE; v=fn(t)
        env=min(1.0,t/.012,max(0.0,(seconds-t)/.05))
        a.append(math.tanh(v)*env*.55); b.append(math.tanh(v)*env*.52)
    write_wav(name,a,b)
sfx("wood_knock.wav",.55,lambda t: (math.exp(-t*11)*(.55*math.sin(2*math.pi*68*t)+.18*math.sin(2*math.pi*113*t))))
sfx("door_creak.wav",1.8,lambda t: (math.sin(math.pi*t/1.8)**1.6)*(.25*math.sin(2*math.pi*(92+22*math.sin(t*2))*t)+.08*math.sin(2*math.pi*181*t)))
