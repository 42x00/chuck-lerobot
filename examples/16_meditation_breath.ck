// 16_meditation_breath.ck
// Robot performs breathing meditation with synchronized sound
// Slow, organic movements mimicking breath cycles

<<< "🧘 Meditation Breath" >>>;
<<< "The robot will guide a breathing meditation" >>>;
<<< "Follow the robot's rhythm with your breath" >>>;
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

// Ambient sound design
SinOsc carrier => ADSR env => NRev reverb => dac;
SinOsc lfo => blackhole;  // LFO for subtle modulation

env.set(2::second, 1::second, 0.7, 3::second);
0.3 => reverb.mix;
0.2 => carrier.gain;

// Breathing cycle parameters
4.5 => float inhaleTime;    // seconds
4.5 => float exhaleTime;
2.0 => float holdTime;

// Sound parameters
200 => float baseTone;
300 => float peakTone;

// Smooth interpolation function
fun float smoothstep(float t) {
    return t * t * (3.0 - 2.0 * t);
}

// One complete breath cycle
fun void breathCycle(int cycleNum) {
    // ====== INHALE ======
    <<< "Cycle", cycleNum, "- Breathe IN..." >>>;
    
    now => time inhaleStart;
    env.keyOn();
    
    while (now - inhaleStart < inhaleTime::second) {
        (now - inhaleStart) / second / inhaleTime => float progress;
        smoothstep(progress) => float smooth;
        
        // Robot: arms slowly rise and open
        smooth * -25.0 => float lift;         // Rise up
        smooth * -30.0 => float elbow;        // Extend forward
        smooth * -20.0 => float wrist;        // Reach
        (1.0 - smooth) * 50.0 + 20.0 => float grip;  // Open
        
        moveAll(0.0, lift, elbow, wrist, grip);
        
        // Sound: tone rises
        baseTone + smooth * (peakTone - baseTone) => carrier.freq;
        
        50::ms => now;
    }
    
    // ====== HOLD (top) ======
    <<< "  Hold..." >>>;
    holdTime::second => now;
    
    // ====== EXHALE ======
    <<< "  Breathe OUT..." >>>;
    
    now => time exhaleStart;
    
    while (now - exhaleStart < exhaleTime::second) {
        (now - exhaleStart) / second / exhaleTime => float progress;
        smoothstep(progress) => float smooth;
        
        // Robot: arms slowly lower and close
        (1.0 - smooth) * -25.0 => float lift;
        (1.0 - smooth) * -30.0 => float elbow;
        (1.0 - smooth) * -20.0 => float wrist;
        smooth * 50.0 + 20.0 => float grip;  // Close
        
        moveAll(0.0, lift, elbow, wrist, grip);
        
        // Sound: tone lowers
        peakTone - smooth * (peakTone - baseTone) => carrier.freq;
        
        50::ms => now;
    }
    
    env.keyOff();
    
    // ====== HOLD (bottom) ======
    <<< "  Hold..." >>>;
    holdTime::second => now;
    <<< "" >>>;
}

// Initial position
moveAll(0.0, 0.0, 0.0, 0.0, 50.0);
2::second => now;

<<< "🧘 Beginning meditation..." >>>;
<<< "Breathe with the robot..." >>>;
<<< "" >>>;

// 5 breath cycles
for (1 => int i; i <= 5; i++) {
    breathCycle(i);
}

// Final rest position
<<< "🙏 Meditation complete" >>>;
<<< "Returning to rest..." >>>;
moveAll(0.0, 0.0, 0.0, 0.0, 50.0);
3::second => now;

// Soft ending chime
env.keyOn();
Std.mtof(72) => carrier.freq;  // High C
2::second => now;
env.keyOff();
1::second => now;

<<< "Namaste 🙏" >>>;
