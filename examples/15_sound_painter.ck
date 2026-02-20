// 15_sound_painter.ck
// Robot "paints" in 3D space while synthesizing sounds
// Position in space controls the audio synthesis parameters

<<< "🎨 Sound Painter" >>>;
<<< "The robot draws sonic sculptures in space" >>>;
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

// Complex audio synthesis chain
SawOsc osc1 => LPF filter1 => NRev reverb => dac;
TriOsc osc2 => HPF filter2 => reverb;
SqrOsc osc3 => BPF filter3 => dac;

0.15 => osc1.gain;
0.12 => osc2.gain;
0.08 => osc3.gain;

2000 => filter1.freq;
500 => filter2.freq;
1000 => filter3.freq;
1.0 => filter3.Q;

0.15 => reverb.mix;

// Drawing parameters
class Point3D {
    float x, y, z;
}

// Convert 3D position to joint angles and sound
fun void drawPoint(Point3D p, dur holdTime) {
    // Map 3D space (-1 to 1) to robot joint angles
    p.x * 45.0 => float pan;        // shoulder_pan: ±45°
    p.y * 30.0 => float lift;       // shoulder_lift: ±30°
    p.z * 40.0 + 20.0 => float elbow;  // elbow: 20-60° (forward reach)
    
    // Wrist and gripper based on position
    (p.x + p.y) * 15.0 => float wrist;
    (p.z + 1.0) * 50.0 => float gripper;  // 0-100 based on depth
    
    // Move robot
    moveAll(pan, lift, elbow, wrist, gripper);
    
    // Synthesize sound based on position
    // X controls frequency
    200 + (p.x + 1.0) * 400 => float baseFreq;
    baseFreq => osc1.freq;
    baseFreq * 1.5 => osc2.freq;
    baseFreq * 2.0 => osc3.freq;
    
    // Y controls filter cutoff
    500 + (p.y + 1.0) * 2000 => filter1.freq;
    
    // Z controls resonance and reverb
    (p.z + 1.0) * 5.0 => filter3.Q;
    (p.z + 1.0) * 0.15 => reverb.mix;
    
    holdTime => now;
}

// 3D Lissajous curve (parametric 3D drawing)
fun void drawLissajous(float duration, float freqX, float freqY, float freqZ) {
    now => time start;
    Point3D p;
    
    while (now - start < duration::second) {
        (now - start) / second => float t;
        
        // Lissajous equations - creates beautiful 3D curves
        Math.sin(2 * pi * freqX * t) => p.x;
        Math.sin(2 * pi * freqY * t + pi/4) => p.y;
        Math.sin(2 * pi * freqZ * t + pi/2) => p.z;
        
        drawPoint(p, 50::ms);
    }
}

// Spiral drawing
fun void drawSpiral(float duration, float rotations) {
    now => time start;
    Point3D p;
    
    while (now - start < duration::second) {
        (now - start) / second / duration => float progress;  // 0 to 1
        
        progress * rotations * 2 * pi => float angle;
        
        // Expanding spiral
        progress * Math.cos(angle) => p.x;
        progress * Math.sin(angle) => p.y;
        Math.sin(progress * pi) => p.z;  // Up and down
        
        drawPoint(p, 50::ms);
    }
}

// Figure-8 drawing
fun void drawFigure8(float duration) {
    now => time start;
    Point3D p;
    
    while (now - start < duration::second) {
        (now - start) / second / duration => float progress;
        progress * 2 * pi => float angle;
        
        // Figure 8 (infinity symbol)
        Math.sin(angle) => p.x;
        Math.sin(angle * 2) / 2.0 => p.y;
        Math.cos(angle) * 0.5 => p.z;
        
        drawPoint(p, 50::ms);
    }
}

// === PERFORMANCE ===

<<< "🎨 Starting sound painting performance..." >>>;
<<< "" >>>;

// Move to starting position
Point3D start;
0.0 => start.x => start.y => start.z;
drawPoint(start, 2::second);

<<< "Drawing 1: Lissajous Curve (3:5:7 ratio)" >>>;
drawLissajous(12.0, 0.3, 0.5, 0.7);

<<< "" >>>;
<<< "Drawing 2: Expanding Spiral" >>>;
1::second => now;
drawSpiral(10.0, 3.0);

<<< "" >>>;
<<< "Drawing 3: Figure-8 Flow" >>>;
1::second => now;
drawFigure8(8.0);

<<< "" >>>;
<<< "Drawing 4: Harmonic Interference" >>>;
1::second => now;
drawLissajous(10.0, 0.4, 0.6, 0.5);

// Return to center
<<< "" >>>;
<<< "🏁 Returning to center..." >>>;
drawPoint(start, 2::second);

<<< "" >>>;
<<< "🎨 Sound painting complete!" >>>;
<<< "The robot has drawn sonic sculptures in 3D space." >>>;
