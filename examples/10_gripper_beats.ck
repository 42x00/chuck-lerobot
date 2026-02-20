// 10_gripper_beats.ck
// Rhythmic gripper control - open and close to the beat
// Updated to use PERCENTAGE (0-100) for gripper

<<< "ChucK Gripper Beats" >>>;
<<< "Control gripper with rhythm!" >>>;
<<< "Using 0-100 percentage for gripper" >>>;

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

// Create drum sounds
SndBuf kick => dac;
SndBuf snare => dac;
me.dir() + "audio/kick.wav" => kick.read;
me.dir() + "audio/snare.wav" => snare.read;

// If no audio files, use synthesized sounds
SqrOsc synthKick => ADSR kickEnv => dac;
kickEnv.set(10::ms, 100::ms, 0.0, 10::ms);
0.4 => synthKick.gain;
60 => synthKick.freq;

SqrOsc synthSnare => ADSR snareEnv => dac;
snareEnv.set(1::ms, 50::ms, 0.0, 10::ms);
0.2 => synthSnare.gain;
200 => synthSnare.freq;

// Tempo
120 => float bpm;
60.0 / bpm => float beatDuration;
beatDuration::second => dur beat;

// Gripper is joint 4
4 => int GRIPPER;

// Beat patterns
fun void kickBeat() {
    kickEnv.keyOn();
    // Open gripper on kick
    moveJoint(GRIPPER, 20.0);  // 20% open
}

fun void snareBeat() {
    snareEnv.keyOn();
    // Close gripper on snare
    moveJoint(GRIPPER, 80.0);  // 80% closed
}

fun void rest() {
    // Return to middle
    moveJoint(GRIPPER, 50.0);  // 50% half open
}

<<< "" >>>;
<<< "🥁 Starting beat sequence..." >>>;
<<< "Tempo:", bpm, "BPM" >>>;
<<< "Gripper will open/close to the rhythm" >>>;
<<< "" >>>;

// Main beat loop
while (true) {
    // Bar 1: Basic beat
    kickBeat();
    beat => now;
    
    rest();
    beat / 2 => now;
    
    snareBeat();
    beat => now;
    
    rest();
    beat / 2 => now;
    
    // Bar 2: Add variation
    kickBeat();
    beat => now;
    
    kickBeat();
    beat / 2 => now;
    
    snareBeat();
    beat => now;
    
    rest();
    beat / 2 => now;
    
    // Bar 3: Faster pattern
    kickBeat();
    beat / 2 => now;
    
    rest();
    beat / 4 => now;
    
    kickBeat();
    beat / 4 => now;
    
    snareBeat();
    beat => now;
    
    rest();
    beat / 2 => now;
    
    // Bar 4: Build up
    kickBeat();
    beat / 2 => now;
    
    snareBeat();
    beat / 2 => now;
    
    kickBeat();
    beat / 2 => now;
    
    snareBeat();
    beat / 2 => now;
}
