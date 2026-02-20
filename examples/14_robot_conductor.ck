// 14_robot_conductor.ck
// The robot conducts a musical piece with synchronized gestures
// Based on conducting patterns and musical phrasing

<<< "🎼 Robot Conductor" >>>;
<<< "The robot will conduct a short musical piece" >>>;
<<< "" >>>;

// Setup OSC
OscOut xmit;
xmit.dest("localhost", 5000);

// Function to move all joints smoothly
fun void moveAll(float pan, float lift, float elbow, float wrist, float gripper) {
    xmit.start("/robot/all");
    pan => xmit.add;
    lift => xmit.add;
    elbow => xmit.add;
    wrist => xmit.add;
    gripper => xmit.add;
    xmit.send();
}

// Orchestra setup
SinOsc violins => ADSR violinEnv => NRev violinRev => dac;
TriOsc cellos => ADSR celloEnv => dac;
SqrOsc brass => ADSR brassEnv => dac;

violinEnv.set(100::ms, 200::ms, 0.6, 300::ms);
celloEnv.set(200::ms, 400::ms, 0.4, 500::ms);
brassEnv.set(50::ms, 300::ms, 0.5, 400::ms);

0.05 => violinRev.mix;
0.2 => violins.gain;
0.15 => cellos.gain;
0.1 => brass.gain;

// Conducting gesture functions
fun void downbeat(float intensity) {
    // Strong downward gesture - conducting beat 1
    moveAll(0.0, 20.0 * intensity, -10.0, 15.0, 30.0);
}

fun void upbeat() {
    // Lift up - preparing next beat
    moveAll(0.0, -15.0, 10.0, -10.0, 40.0);
}

fun void sidebeat(float direction) {
    // Side motion - beats 2 and 3
    moveAll(25.0 * direction, 0.0, 0.0, 0.0, 35.0);
}

fun void crescendo(float amount) {
    // Growing gesture - arms spread
    moveAll(0.0, -20.0, -20.0 * amount, 0.0, 20.0);
}

fun void cutoff() {
    // Sharp stop - fist closed
    moveAll(0.0, -10.0, 10.0, 20.0, 90.0);
}

// Musical phrases
fun void playChord(float note1, float note2, float note3, dur length) {
    Std.mtof(note1) => violins.freq;
    Std.mtof(note2) => cellos.freq;
    Std.mtof(note3) => brass.freq;
    
    violinEnv.keyOn();
    celloEnv.keyOn();
    brassEnv.keyOn();
    
    length => now;
    
    violinEnv.keyOff();
    celloEnv.keyOff();
    brassEnv.keyOff();
}

// Tempo
100 => float bpm;
60.0 / bpm => float beatDuration;
beatDuration::second => dur beat;

// Move to starting position - conductor ready
<<< "🎭 Taking conducting position..." >>>;
moveAll(0.0, -20.0, -15.0, 0.0, 30.0);
2::second => now;

<<< "" >>>;
<<< "🎼 Beginning performance..." >>>;
<<< "" >>>;

// === PHRASE 1: Opening (C Major) ===
<<< "Phrase 1: Opening..." >>>;
downbeat(1.0);
playChord(60, 64, 67, beat);  // C major

upbeat();
playChord(62, 65, 69, beat/2);  // Dm
playChord(64, 67, 71, beat/2);  // Em

sidebeat(1.0);
playChord(65, 69, 72, beat);  // F major

sidebeat(-1.0);
playChord(67, 71, 74, beat);  // G major

beat/2 => now;

// === PHRASE 2: Building ===
<<< "Phrase 2: Building..." >>>;
downbeat(1.2);
playChord(64, 67, 71, beat * 1.5);  // Em

crescendo(0.5);
playChord(65, 69, 72, beat);  // F

crescendo(0.8);
playChord(67, 71, 74, beat);  // G

crescendo(1.0);
playChord(69, 72, 76, beat * 1.5);  // Am - building!

beat/2 => now;

// === PHRASE 3: Climax ===
<<< "Phrase 3: Climax!" >>>;
downbeat(1.5);
playChord(72, 76, 79, beat * 2);  // C major (high) - BIG!

upbeat();
beat/2 => now;

downbeat(1.3);
playChord(71, 74, 77, beat);  // B diminished

sidebeat(1.0);
playChord(69, 72, 76, beat);  // Am

sidebeat(-1.0);
playChord(67, 71, 74, beat * 1.5);  // G major

beat/2 => now;

// === PHRASE 4: Resolution ===
<<< "Phrase 4: Resolution..." >>>;
downbeat(0.8);
playChord(65, 69, 72, beat);  // F

upbeat();
playChord(64, 67, 71, beat);  // Em

downbeat(1.0);
playChord(62, 65, 69, beat);  // Dm

upbeat();
beat => now;

// === FINALE ===
<<< "Finale!" >>>;
downbeat(1.5);
playChord(60, 64, 67, beat * 3);  // C major - final chord

1::second => now;

cutoff();  // Sharp conducting cutoff
100::ms => now;

<<< "" >>>;
<<< "🎭 Performance complete!" >>>;
<<< "Taking a bow..." >>>;

// Bow gesture
moveAll(0.0, 40.0, 45.0, 30.0, 50.0);
1::second => now;
moveAll(0.0, -20.0, -15.0, 0.0, 30.0);
1::second => now;

<<< "" >>>;
<<< "👏 Thank you for watching!" >>>;
2::second => now;
