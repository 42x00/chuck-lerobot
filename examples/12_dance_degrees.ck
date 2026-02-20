// 12_dance_degrees.ck
// Robot dance using DEGREES

<<< "ChucK Robot Dance - Using Degrees" >>>;
<<< "5-part dance sequence starting..." >>>;
<<< "" >>>;

// Setup OSC
OscOut xmit;
xmit.dest("localhost", 5000);

// Function to send ALL joints (in DEGREES, gripper 0-100)
fun void moveAll(float pan, float lift, float elbow, float wrist, float gripper) {
    xmit.start("/robot/all");
    pan => xmit.add;
    lift => xmit.add;
    elbow => xmit.add;
    wrist => xmit.add;
    gripper => xmit.add;
    xmit.send();
}

// Function to send single joint
fun void moveJoint(int joint, float value) {
    xmit.start("/robot/joint");
    joint => xmit.add;
    value => xmit.add;
    xmit.send();
}

// Create sounds
SinOsc melody => dac;
TriOsc bass => dac;
0.3 => melody.gain;
0.2 => bass.gain;

// Musical scale
[60, 62, 64, 65, 67, 69, 71, 72] @=> int scale[];

// Move to start position
<<< "📍 Moving to start position..." >>>;
moveAll(0.0, 0.0, 0.0, 0.0, 50.0);
1::second => now;

// Part 1: Wave Dance
<<< "" >>>;
<<< "🌊 Part 1: Wave Dance" >>>;
for (0 => int i; i < 8; i++) {
    i * 10.0 - 35.0 => float angle;  // -35 to +35 degrees
    moveJoint(0, angle);  // shoulder_pan
    
    Std.mtof(scale[i]) => melody.freq;
    200::ms => now;
}
moveJoint(0, 0.0);  // Back to center
500::ms => now;

// Part 2: Lift Dance
<<< "" >>>;
<<< "⬆️ Part 2: Lift Dance" >>>;
for (0 => int i; i < 4; i++) {
    // Lift up
    moveJoint(1, -30.0);  // shoulder_lift up
    400 => melody.freq;
    300::ms => now;
    
    // Lift down
    moveJoint(1, 30.0);   // shoulder_lift down
    300 => melody.freq;
    300::ms => now;
}
moveJoint(1, 0.0);  // Back to center
500::ms => now;

// Part 3: Elbow Pump
<<< "" >>>;
<<< "💪 Part 3: Elbow Pump" >>>;
for (0 => int i; i < 4; i++) {
    // Extend
    moveJoint(2, -30.0);  // elbow extend
    350 => melody.freq;
    250::ms => now;
    
    // Flex
    moveJoint(2, 30.0);   // elbow flex
    280 => melody.freq;
    250::ms => now;
}
moveJoint(2, 0.0);  // Back to center
500::ms => now;

// Part 4: Gripper Rhythm
<<< "" >>>;
<<< "✊ Part 4: Gripper Rhythm" >>>;
for (0 => int i; i < 6; i++) {
    // Close
    moveJoint(4, 80.0);
    500 => melody.freq;
    200::ms => now;
    
    // Open
    moveJoint(4, 20.0);
    400 => melody.freq;
    200::ms => now;
}
moveJoint(4, 50.0);  // Half open
500::ms => now;

// Part 5: Spin Finale
<<< "" >>>;
<<< "🌀 Part 5: Spin Finale" >>>;
for (0 => int i; i < 16; i++) {
    i * 360.0 / 16.0 - 180.0 => float angle;  // Full rotation
    if (angle > 60.0) 60.0 => angle;      // Limit to safe range
    if (angle < -60.0) -60.0 => angle;
    
    moveJoint(0, angle);
    Std.mtof(60 + i) => melody.freq;
    150::ms => now;
}

// Return to center
<<< "" >>>;
<<< "📍 Returning to center..." >>>;
moveAll(0.0, 0.0, 0.0, 0.0, 50.0);
1::second => now;

<<< "" >>>;
<<< "🎉 Dance Complete!" >>>;
<<< "Press Ctrl+C in Python terminal to stop" >>>;
