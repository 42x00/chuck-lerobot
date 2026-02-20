// 17_glitch_dance.ck
// Glitchy, robotic, experimental performance
// Random stutters, digital artifacts, and mechanical aesthetics

<<< "⚡ GLITCH DANCE" >>>;
<<< "Experimental robot + glitch music performance" >>>;
<<< "" >>>;

// Setup OSC
OscOut xmit;
xmit.dest("localhost", 5000);

fun void moveAll(float pan, float lift, float elbow, float wrist, float gripper) {
    xmit.start("/robot/all");
    pan => xmit.add;
    lift => xmit.add;
    elbow => xmit.add;
    wrist => xmit.add;
    gripper => xmit.add;
    xmit.send();
}

// Glitch sound design
SqrOsc glitchOsc => BiQuad bitcrush => NRev verb => dac;
Noise noise => HPF noiseFilter => dac;
SinOsc sub => dac;

0.3 => glitchOsc.gain;
0.05 => noise.gain;
0.2 => sub.gain;
0.3 => verb.mix;

2000 => noiseFilter.freq;

// Random generator
Math.srandom(1337);

// Glitch gesture - random stutter
fun void glitchMove() {
    Math.random2f(-50, 50) => float pan;
    Math.random2f(-40, 40) => float lift;
    Math.random2f(-30, 30) => float elbow;
    Math.random2f(-25, 25) => float wrist;
    Math.random2f(20, 80) => float grip;
    
    moveAll(pan, lift, elbow, wrist, grip);
    
    // Glitch sound
    Math.random2f(100, 800) => glitchOsc.freq;
    Math.random2f(8000, 15000) => noiseFilter.freq;
}

// Freeze frame - hold position
fun void freeze(dur holdTime) {
    // Don't send new position, just hold
    // Deep sub bass
    30 => sub.freq;
    holdTime => now;
}

// Rapid fire sequence
fun void rapidFire(int count) {
    for (0 => int i; i < count; i++) {
        glitchMove();
        Math.random2f(200, 1000) => glitchOsc.freq;
        Math.random2(30, 100)::ms => now;
    }
}

// Slow drift
fun void drift(float duration) {
    now => time start;
    
    // Random target
    Math.random2f(-40, 40) => float targetPan;
    Math.random2f(-30, 30) => float targetLift;
    Math.random2f(-20, 40) => float targetElbow;
    
    while (now - start < duration::second) {
        (now - start) / second / duration => float t;
        
        targetPan * t => float pan;
        targetLift * t => float lift;
        targetElbow * t => float elbow;
        Math.sin(t * pi) * 20.0 => float wrist;
        50.0 => float grip;
        
        moveAll(pan, lift, elbow, wrist, grip);
        
        // Evolving drone
        200 + t * 300 => glitchOsc.freq;
        8000 + t * 7000 => noiseFilter.freq;
        
        100::ms => now;
    }
}

// === PERFORMANCE ===

<<< "⚡ INITIALIZING..." >>>;
moveAll(0, 0, 0, 0, 50);
1::second => now;

// Section 1: Glitch Burst
<<< "" >>>;
<<< "▶ Section 1: BURST" >>>;
rapidFire(20);
freeze(500::ms);

// Section 2: Stutter Steps
<<< "▶ Section 2: STUTTER" >>>;
for (0 => int i; i < 8; i++) {
    glitchMove();
    400 + i * 50 => glitchOsc.freq;
    150::ms => now;
    
    freeze(100::ms);
}

// Section 3: Slow Corruption
<<< "▶ Section 3: CORRUPTION" >>>;
drift(5.0);

// Section 4: Digital Seizure
<<< "▶ Section 4: OVERLOAD" >>>;
for (0 => int i; i < 15; i++) {
    rapidFire(5);
    
    // Harsh noise burst
    1.0 => noise.gain;
    50::ms => now;
    0.05 => noise.gain;
    
    freeze(200::ms);
}

// Section 5: Decomposition
<<< "▶ Section 5: DECOMPOSE" >>>;
for (0 => int i; i < 30; i++) {
    30 - i => int stepsRemaining;
    
    if (stepsRemaining > 0) {
        glitchMove();
        Math.random2f(50, 600) => glitchOsc.freq;
        Math.random2(50, 300)::ms => now;
    }
    
    // Increasing freeze time
    i * 30::ms => now;
}

// Section 6: Reboot
<<< "▶ Section 6: REBOOT" >>>;
// Slow return to center with system startup sounds
for (0 => int step; step < 10; step++) {
    step / 10.0 => float progress;
    
    // Move toward center gradually
    50.0 * (1.0 - progress) * Math.random2f(-1, 1) => float pan;
    40.0 * (1.0 - progress) * Math.random2f(-1, 1) => float lift;
    30.0 * (1.0 - progress) * Math.random2f(-1, 1) => float elbow;
    
    moveAll(pan, lift, elbow, 0, 50);
    
    // System beep
    400 + step * 100 => glitchOsc.freq;
    100::ms => now;
    300::ms => now;
}

// Final position - stable
moveAll(0, 0, 0, 0, 50);
1::second => now;

// Boot complete sound
<<< "" >>>;
<<< "✅ SYSTEM ONLINE" >>>;
Std.mtof(60) => glitchOsc.freq;
500::ms => now;

<<< "" >>>;
<<< "⚡ Glitch performance complete" >>>;
