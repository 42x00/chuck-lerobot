// 11_wave_degrees.ck
// Wave motion using DEGREES (correct for SO-101)

<<< "ChucK Wave Motion - Using Degrees" >>>;
<<< "Moving shoulder_pan smoothly..." >>>;

// Setup OSC
OscOut xmit;
xmit.dest("localhost", 5000);

// Function to send joint command (in DEGREES)
fun void moveJoint(int joint, float degrees) {
    xmit.start("/robot/joint");
    joint => xmit.add;
    degrees => xmit.add;
    xmit.send();
}

// Create oscillator for sound
SinOsc motion => dac;
0.3 => motion.gain;

// Wave parameters
40.0 => float amplitude;  // +/- 40 degrees
0.3 => float frequency;   // 0.3 Hz (slow wave)

<<< "Starting wave motion..." >>>;
<<< "Shoulder will rotate +/- 40 degrees" >>>;
<<< "Press Ctrl+C to stop" >>>;
<<< "" >>>;

// Main loop
0 => int count;
while (true) {
    // Calculate smooth wave in degrees
    now/second => float t;
    amplitude * Math.sin(2 * pi * frequency * t) => float degrees;
    
    // Move robot shoulder_pan (joint 0)
    moveJoint(0, degrees);
    
    // Play corresponding sound
    440 + (degrees * 5) => motion.freq;
    
    // Print status every second
    count++;
    if (count % 10 == 0) {
        <<< "Position:", degrees, "degrees" >>>;
    }
    
    // Update at 10Hz
    100::ms => now;
}
