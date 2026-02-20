// 13_gripper_music.ck
// Gripper opens/closes to music beats - DEGREES version

<<< "ChucK Gripper Music" >>>;
<<< "Gripper will dance to the beat!" >>>;

// Setup OSC
OscOut xmit;
xmit.dest("localhost", 5000);

// Function to send joint command
fun void moveJoint(int joint, float value) {
    xmit.start("/robot/joint");
    joint => xmit.add;
    value => xmit.add;
    xmit.send();
}

// Create drum sounds with ADSR
SqrOsc kick => ADSR kickEnv => dac;
kickEnv.set(10::ms, 100::ms, 0.0, 10::ms);
0.4 => kick.gain;
60 => kick.freq;

SqrOsc snare => ADSR snareEnv => dac;
snareEnv.set(1::ms, 50::ms, 0.0, 10::ms);
0.2 => snare.gain;
200 => snare.freq;

// Tempo
120 => float bpm;
60.0 / bpm => float beatDuration;
beatDuration::second => dur beat;

// Gripper is joint 4 (uses 0-100 range)
4 => int GRIPPER;

// Beat functions
fun void kickBeat() {
    kickEnv.keyOn();
    moveJoint(GRIPPER, 20.0);  // Open wide
}

fun void snareBeat() {
    snareEnv.keyOn();
    moveJoint(GRIPPER, 80.0);  // Close
}

fun void rest() {
    moveJoint(GRIPPER, 50.0);  // Middle
}

<<< "" >>>;
<<< "🥁 Starting at 120 BPM..." >>>;
<<< "Watch the gripper dance!" >>>;
<<< "" >>>;

// Main beat loop
while (true) {
    // 4/4 time signature
    
    // Beat 1
    kickBeat();
    beat => now;
    
    // Beat 2
    rest();
    beat / 2 => now;
    snareBeat();
    beat / 2 => now;
    
    // Beat 3
    kickBeat();
    beat / 2 => now;
    rest();
    beat / 2 => now;
    
    // Beat 4
    snareBeat();
    beat => now;
}
