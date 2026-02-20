// 18_reactive_theremin.ck
// Robot acts like a theremin - position controls sound
// Autonomous motion creates evolving soundscapes

<<< "🎹 Reactive Theremin Robot" >>>;
<<< "Robot position controls audio synthesis" >>>;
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

// Rich synthesis setup
SinOsc carrier => ADSR env => LPF lpf => NRev reverb => dac.left;
TriOsc modulator => dac.right;
SawOsc sub => LPF subFilter => dac;

env.set(500::ms, 300::ms, 0.6, 800::ms);
0.25 => carrier.gain;
0.15 => modulator.gain;
0.1 => sub.gain;

3000 => lpf.freq;
4.0 => lpf.Q;
200 => subFilter.freq;

0.25 => reverb.mix;

env.keyOn();

// Motion pattern - creates evolving gestures
class MotionState {
    float pan, lift, elbow, wrist, grip;
}

fun void updateRobotAndSound(MotionState state) {
    // Send robot command
    moveAll(state.pan, state.lift, state.elbow, state.wrist, state.grip);
    
    // Map robot position to sound parameters
    // Pan controls main frequency (200-800 Hz)
    300 + (state.pan / 90.0 + 1.0) * 250 => float carrierFreq;
    carrierFreq => carrier.freq;
    
    // Lift controls modulator (harmony)
    carrierFreq * (1.5 + state.lift / 180.0) => modulator.freq;
    
    // Elbow controls filter cutoff
    800 + (state.elbow / 90.0 + 1.0) * 2000 => lpf.freq;
    
    // Wrist controls reverb
    0.15 + (state.wrist / 90.0 + 1.0) * 0.2 => reverb.mix;
    
    // Gripper controls sub bass
    50 + (state.grip / 100.0) * 100 => sub.freq;
}

// Perlin-like smooth random walk
class RandomWalker {
    float value;
    float velocity;
    float target;
    float minVal, maxVal;
    
    fun float step(float deltaTime, float smoothing) {
        // Occasionally pick new target
        if (Math.randomf() < 0.02) {
            Math.random2f(minVal, maxVal) => target;
        }
        
        // Move toward target
        (target - value) * deltaTime * smoothing => float force;
        force +=> velocity;
        velocity * 0.95 => velocity;  // Damping
        
        velocity * deltaTime +=> value;
        
        // Clamp
        if (value < minVal) minVal => value;
        if (value > maxVal) maxVal => value;
        
        return value;
    }
    
    fun void init(float min, float max, float initial) {
        min => minVal;
        max => maxVal;
        initial => value;
        initial => target;
        0 => velocity;
    }
}

// Create walkers for each joint
RandomWalker panWalker, liftWalker, elbowWalker, wristWalker, gripWalker;

panWalker.init(-45.0, 45.0, 0.0);
liftWalker.init(-30.0, 30.0, 0.0);
elbowWalker.init(-20.0, 40.0, 10.0);
wristWalker.init(-25.0, 25.0, 0.0);
gripWalker.init(20.0, 80.0, 50.0);

<<< "🎹 Starting theremin performance..." >>>;
<<< "The robot will play itself for 60 seconds" >>>;
<<< "" >>>;

// Performance duration
60 => float performanceDuration;
now => time start;

MotionState state;
0 => int frameCount;

// Main performance loop
while (now - start < performanceDuration::second) {
    0.05 => float dt;  // 50ms update
    
    // Update all walker positions
    panWalker.step(dt, 2.0) => state.pan;
    liftWalker.step(dt, 1.5) => state.lift;
    elbowWalker.step(dt, 1.8) => state.elbow;
    wristWalker.step(dt, 2.5) => state.wrist;
    gripWalker.step(dt, 1.2) => state.grip;
    
    // Update robot and sound
    updateRobotAndSound(state);
    
    // Progress indicator
    frameCount++;
    if (frameCount % 40 == 0) {  // Every 2 seconds
        (now - start) / second => float elapsed;
        <<< "Time:", elapsed $ int, "s | Freq:", carrier.freq() $ int, "Hz" >>>;
    }
    
    50::ms => now;
}

<<< "" >>>;
<<< "🎹 Performance complete!" >>>;
<<< "Returning to rest position..." >>>;

env.keyOff();

moveAll(0, 0, 0, 0, 50);
2::second => now;

<<< "Theremin session ended" >>>;
