// 2_musical_scale.ck
// Play a C major scale

<<< "Playing C major scale..." >>>;

// MIDI note numbers for C major scale
[60, 62, 64, 65, 67, 69, 71, 72] @=> int scale[];

// Create oscillator
SinOsc s => dac;
0.5 => s.gain;

// Play each note
for (0 => int i; i < scale.size(); i++) {
    // Convert MIDI note to frequency
    Std.mtof(scale[i]) => s.freq;
    
    // Print current note
    <<< "Playing note:", scale[i], "freq:", s.freq() >>>;
    
    // Play for 200ms
    200::ms => now;
}

<<< "Scale complete!" >>>;
