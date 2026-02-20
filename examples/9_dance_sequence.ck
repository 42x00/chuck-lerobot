// 9_dance_sequence.ck
// Choreographed robot dance with music
// Updated to use DEGREES

<<< "ChucK Robot Dance Sequence" >>>;
<<< "Using DEGREES for joint control" >>>;

// Setup OSC
OscOut xmit;
xmit.dest("localhost", 5000);

// Function to send joint command (degrees or gripper %)
fun void moveJoint(int joint, float value) {
    xmit.start("/robot/joint");
    joint => xmit.add;
    value => xmit.add;
    xmit.send();
}

// Function to move all joints at once
// Joints 0-3: degrees, Joint 4: gripper 0-100
fun void moveAll(float pan, float lift, float elbow, float wrist, float gripper) {
    xmit.start("/robot/all");
    pan => xmit.add;
    lift => xmit.add;
    elbow => xmit.add;
    wrist => xmit.add;
    gripper => xmit.add;
    xmit.send();
}

// Create instruments
SinOsc melody => dac;
0.3 => melody.gain;

TriOsc bass => dac;
0.2 => bass.gain;

// Musical scale (C major)
[60, 62, 64, 65, 67, 69, 71, 72] @=> int scale[];

// Dance move: Wave
fun void danceWave(dur duration) {
    <<< "  🌊 Wave motion..." >>>;
    now => time start;
    
    while (now - start < duration) {
        now/second => float t;
        Math.sin(t * 4) => float wave;
        
        wave * 40.0 => float pan;  // ±40 degrees
        wave * 15.0 => float lift; // ±15 degrees
        
        moveJoint(0, pan);   // shoulder_pan
        moveJoint(1, lift);  // shoulder_lift
        
        50::ms => now;
    }
}

// Dance move: Reach
fun void danceReach(dur duration) {
    <<< "  👋 Reaching motion..." >>>;
    
    // Reach forward
    moveAll(0.0, -20.0, -30.0, 0.0, 50.0);
    duration / 2 => now;
    
    // Pull back
    moveAll(0.0, 20.0, 30.0, 0.0, 50.0);
    duration / 2 => now;
}

// Dance move: Twist
fun void danceTwist(dur duration) {
    <<< "  🌀 Twisting motion..." >>>;
    
    // Twist left
    moveAll(-35.0, 0.0, 0.0, 0.0, 50.0);
    duration / 2 => now;
    
    // Twist right
    moveAll(35.0, 0.0, 0.0, 0.0, 50.0);
    duration / 2 => now;
}

// Dance move: Pump
fun void dancePump(dur duration) {
    <<< "  💪 Pumping motion..." >>>;
    
    for (0 => int i; i < 3; i++) {
        // Extend
        moveJoint(2, -30.0);  // elbow extend
        duration / 6 => now;
        
        // Flex
        moveJoint(2, 30.0);  // elbow flex
        duration / 6 => now;
    }
}

// Play note and move
fun void playAndMove(int note, float duration_sec) {
    Std.mtof(note) => melody.freq;
    Std.mtof(note - 12) => bass.freq;
    
    // Map note to position (higher notes = lift up)
    (note - 60.0) / 12.0 => float normalized;
    normalized * 50.0 - 25.0 => float liftDegrees;  // -25° to +25°
    
    moveJoint(1, liftDegrees);  // shoulder_lift
    
    duration_sec::second => now;
}

// Main dance routine
<<< "" >>>;
<<< "🎭 Starting Robot Dance Performance!" >>>;
<<< "=================================" >>>;

// Start position
<<< "" >>>;
<<< "📍 Moving to start position..." >>>;
moveAll(0.0, 0.0, 0.0, 0.0, 50.0);
1::second => now;

// Part 1: Musical Scale with Movement
<<< "" >>>;
<<< "🎵 Part 1: Musical Scale" >>>;
for (0 => int i; i < scale.size(); i++) {
    playAndMove(scale[i], 0.3);
}
0.5::second => now;

// Part 2: Wave Dance
<<< "" >>>;
<<< "🎵 Part 2: Wave Dance" >>>;
danceWave(2::second);
0.5::second => now;

// Part 3: Reach and Pull
<<< "" >>>;
<<< "🎵 Part 3: Reach Sequence" >>>;
for (0 => int i; i < 2; i++) {
    danceReach(1::second);
}
0.5::second => now;

// Part 4: Twist Dance
<<< "" >>>;
<<< "🎵 Part 4: Twist Sequence" >>>;
for (0 => int i; i < 2; i++) {
    danceTwist(1::second);
}
0.5::second => now;

// Part 5: Pump It Up
<<< "" >>>;
<<< "🎵 Part 5: Pump Sequence" >>>;
dancePump(2::second);
0.5::second => now;

// Finale: Fast scale
<<< "" >>>;
<<< "🎵 Finale!" >>>;
for (0 => int i; i < scale.size(); i++) {
    playAndMove(scale[i], 0.15);
}

// Return to center
<<< "" >>>;
<<< "📍 Returning to center..." >>>;
moveAll(0.0, 0.0, 0.0, 0.0, 50.0);
1::second => now;

<<< "" >>>;
<<< "🎉 Dance Complete!" >>>;
<<< "=================================" >>>;
