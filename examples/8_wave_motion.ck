// 8_wave_motion.ck
// Simple wave motion - moves shoulder pan joint back and forth
// Updated to use DEGREES

<<< "ChucK Wave Motion Controller" >>>;
<<< "Moving robot in smooth wave pattern..." >>>;
<<< "Using DEGREES for control" >>>;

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

// Create oscillator for smooth motion and sound
SinOsc motion => dac;
0.3 => motion.gain;

// Wave parameters
40.0 => float amplitude;  // ±40 degrees
0.3 => float frequency;   // 0.3 Hz (slow wave)

<<< "" >>>;
<<< "Starting wave motion (Ctrl+C to stop)..." >>>;
<<< "Shoulder will rotate ±40 degrees" >>>;
<<< "" >>>;

// Main loop
0 => int count;
while (true) {
    // Calculate smooth wave in degrees
    now/second => float t;
    amplitude * Math.sin(2 * pi * frequency * t) => float degrees;
    
    // Move robot shoulder pan (joint 0)
    moveJoint(0, degrees);
    
    // Also play corresponding sound
    220 + (degrees * 3) => motion.freq;
    
    // Print status every second
    count++;
    if (count % 20 == 0) {
        <<< "Position:", degrees $ int, "degrees" >>>;
    }
    
    // Update at 20Hz
    50::ms => now;
}
