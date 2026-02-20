// 1_hello_chuck.ck
// Simple ChucK example - Hello World with sound

// Print to console
<<< "Hello from ChucK!" >>>;

// Create a sine wave oscillator and connect it to speakers
SinOsc s => dac;

// Set frequency (A4 = 440 Hz)
440 => s.freq;

// Set volume (0.0 to 1.0)
0.5 => s.gain;

// Play for 2 seconds
2::second => now;

// Print end message
<<< "Sound complete!" >>>;
