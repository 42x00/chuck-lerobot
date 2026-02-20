// 3_chuck_osc_sender.ck
// Send OSC messages to control robot movements
// Updated to use DEGREES

<<< "ChucK OSC Sender - Robot Controller" >>>;
<<< "Sending robot commands via OSC to localhost:5000" >>>;
<<< "Using DEGREES for joint control" >>>;

// Setup OSC output
OscOut xmit;
xmit.dest("localhost", 5000);

// Function to send joint position command
fun void moveJoint(int joint, float value) {
    xmit.start("/robot/joint");
    joint => xmit.add;
    value => xmit.add;
    xmit.send();
    
    if (joint == 4) {
        <<< "Sent: Joint", joint, "=", value, "%" >>>;
    } else {
        <<< "Sent: Joint", joint, "=", value, "degrees" >>>;
    }
}

// Create a sine wave for smooth motion
SinOsc osc => dac;
0.3 => osc.gain;

// Main loop
<<< "" >>>;
<<< "Starting wave motion on shoulder_pan..." >>>;
<<< "Press Ctrl+C to stop" >>>;
<<< "" >>>;
0 => int count;

while (true) {
    // Generate smooth wave (-1 to 1)
    Math.sin(now/second) => float wave;
    
    // Map to degrees range (±40 degrees)
    wave * 40.0 => float degrees;
    
    // Send to robot joint 0 (shoulder_pan)
    moveJoint(0, degrees);
    
    // Also control sound frequency
    440 + (wave * 200) => osc.freq;
    
    // Update every 100ms
    100::ms => now;
    
    // Print status every second
    count++;
    if (count % 10 == 0) {
        <<< "Position:", degrees, "degrees" >>>;
    }
}
