# 🎭 Advanced Chuck + Robot Examples

These examples showcase artistic and experimental uses of the SO-101 robot arm with Chuck.

## Prerequisites

Make sure you have:
1. ✅ Calibrated your robot (see `CALIBRATION_GUIDE.md`)
2. ✅ Running `7_robot_controller.py` in Terminal 1
3. ✅ Chuck installed and working

---

## 🎼 14. Robot Conductor

**What it does:** The robot conducts a full musical piece with synchronized gestures.

```bash
chuck 14_robot_conductor.ck
```

**Features:**
- 4 musical phrases with crescendos
- Proper conducting gestures (downbeat, upbeat, sidebeat)
- Orchestra simulation (violins, cellos, brass)
- Climax and resolution
- Bowing at the end!

**Duration:** ~45 seconds

**Watch for:**
- Downbeat gestures on strong beats
- Crescendo arm spreads
- Sharp cutoff at the end
- The "bow" gesture

---

## 🎨 15. Sound Painter

**What it does:** Robot draws 3D parametric curves while synthesizing sounds based on spatial position.

```bash
chuck 15_sound_painter.ck
```

**Features:**
- Lissajous curves (3D)
- Expanding spirals
- Figure-8 patterns
- Position-mapped synthesis
- Sonic sculptures

**Duration:** ~45 seconds

**What's happening:**
- X position → Frequency
- Y position → Filter cutoff
- Z position → Resonance & reverb
- Robot "draws" in 3D space
- Sound reflects its spatial position

**Math:** Uses parametric equations to create smooth 3D curves that the robot traces while creating corresponding soundscapes.

---

## 🧘 16. Meditation Breath

**What it does:** Robot guides a breathing meditation with synchronized breath cycles.

```bash
chuck 16_meditation_breath.ck
```

**Features:**
- 5 complete breath cycles
- 4.5s inhale, 2s hold, 4.5s exhale
- Arms rise and open on inhale
- Arms lower and close on exhale
- Ambient soundscape
- Rising/falling tones

**Duration:** ~55 seconds per cycle × 5 = ~4.5 minutes

**Use:** Great for meditation or demonstrating organic robot motion. Follow the robot's rhythm with your breath!

---

## ⚡ 17. Glitch Dance

**What it does:** Experimental glitchy performance with random stutters and digital aesthetics.

```bash
chuck 17_glitch_dance.ck
```

**Features:**
- Random stutter movements
- Glitch audio synthesis
- Digital noise bursts
- Slow corruption drifts
- System "reboot" sequence
- 6 distinct sections

**Duration:** ~45 seconds

**Sections:**
1. **BURST** - Rapid random movements
2. **STUTTER** - Rhythmic glitches
3. **CORRUPTION** - Slow drift with evolving drones
4. **OVERLOAD** - Digital seizure with noise
5. **DECOMPOSE** - Gradual breakdown
6. **REBOOT** - Return to stability

**Warning:** Visually and sonically intense! 

---

## 🎹 18. Reactive Theremin

**What it does:** Robot moves autonomously for 60 seconds, its position continuously controlling sound synthesis in real-time.

```bash
chuck 18_reactive_theremin.ck
```

**Features:**
- Smooth random walk motion
- Real-time position-to-sound mapping
- Evolving soundscapes
- Self-playing instrument
- 60-second autonomous performance

**How it works:**
- Each joint uses a "random walker" algorithm
- Position smoothly drifts between random targets
- Every 50ms, robot position updates sound parameters
- Creates organic, evolving sonic textures

**Watch for:**
- Slow, fluid movements
- Sound changes as robot moves
- Never repeats exactly
- Hypnotic and meditative

---

## 🎨 Creating Your Own

These examples demonstrate advanced techniques:

### 1. **Coordinated Multi-Joint Motion**
All examples move multiple joints together for expressive gestures.

### 2. **Temporal Composition**
Using Chuck's precise timing for choreography.

### 3. **Position-Sound Mapping**
Robot position as a controller for synthesis parameters.

### 4. **Algorithmic Motion**
Mathematical functions (Lissajous, spirals, random walks) create organic movement.

### 5. **Envelope Shaping**
Using ADSR envelopes for musical phrasing.

## 💡 Ideas to Explore

- **Keyboard control:** Real-time robot puppeteering
- **Sensor input:** Use external sensors to influence motion
- **Call and response:** Robot responds to audio input
- **Swarm behavior:** Multiple robots (if you get more!)
- **Notation:** Robot "reads" musical scores
- **Physics simulation:** Robot follows physics-based motion

## 🎓 Chuck Concepts Used

- **OSC (Open Sound Control):** Communication protocol
- **Timing (`=> now`):** Precise temporal control
- **UGens (Unit Generators):** Audio synthesis building blocks
- **ADSR:** Attack-Decay-Sustain-Release envelopes
- **Math functions:** Sine, random, parametric curves
- **Functions:** Code organization and reusability

## 🔧 Customization Tips

1. **Adjust tempo:** Change `bpm` or duration values
2. **Modify ranges:** Adjust degree limits for safety
3. **Change sounds:** Swap oscillators (SinOsc, TriOsc, SawOsc, SqrOsc)
4. **Add effects:** Try Chorus, Delay, Dyno, Echo
5. **Create patterns:** Use loops and arrays for sequences

---

## 🚀 Next Level

Try combining multiple concepts:
- Record robot motion and play it back
- Use MIDI input to control robot
- Create a "robot orchestra" with multiple arms
- Build interactive installations
- Perform live with the robot as your instrument!

---

**Have fun exploring the intersection of music and robotics! 🤖🎵**
