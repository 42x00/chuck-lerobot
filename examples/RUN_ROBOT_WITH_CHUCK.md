# Running Your Robot with Chuck

## 🎉 You've Calibrated! Now Let's Move It!

Your robot is calibrated and ready. Here's how to control it with Chuck.

## 🚀 Quick Start

### Step 1: Start the Robot Controller (Python)

Open a terminal and run:

```bash
cd /Users/yikaili/Downloads/chuck_lerobot/examples
conda activate lerobot

python 7_robot_controller.py \
    --robot-port /dev/tty.usbmodem5A680101711 \
    --robot-id my_follower_arm
```

You should see:
```
🎵 ChucK → Robot Controller
🤖 Initializing robot...
✅ Robot connected!
🎧 OSC Server listening on 127.0.0.1:5000
📡 Waiting for OSC messages from ChucK...
```

**Keep this terminal open!**

### Step 2: Run a Chuck Example (New Terminal)

Open a **second terminal** and run:

```bash
cd /Users/yikaili/Downloads/chuck_lerobot/examples

# Example 1: Simple wave motion
chuck 8_wave_motion.ck
```

**Your robot should start moving!** 🎉

## 🎭 Available Examples

### 8_wave_motion.ck - Simple Wave
**What it does:** Moves the shoulder pan joint back and forth smoothly

```bash
chuck 8_wave_motion.ck
```

- Creates smooth sinusoidal motion
- Plays corresponding sound
- Great first test!
- Press Ctrl+C to stop

### 9_dance_sequence.ck - Choreographed Dance
**What it does:** Full dance routine with multiple movements

```bash
chuck 9_dance_sequence.ck
```

- 5-part dance sequence
- Wave, reach, twist, pump motions
- Musical accompaniment
- Automatically stops when complete

### 10_gripper_beats.ck - Rhythmic Gripper
**What it does:** Opens/closes gripper to a drum beat

```bash
chuck 10_gripper_beats.ck
```

- 120 BPM rhythm
- Gripper synced to beat
- Infinite loop
- Press Ctrl+C to stop

## 🎮 Joint IDs Reference

When writing your own Chuck scripts:

```
Joint 0: shoulder_pan   (base rotation)
Joint 1: shoulder_lift  (shoulder up/down)
Joint 2: elbow_flex     (elbow bend)
Joint 3: wrist_flex     (wrist up/down)
Joint 4: gripper        (open/close)
```

Position values: `0.0` to `1.0`
- `0.0` = Minimum position
- `0.5` = Middle position (calibrated center)
- `1.0` = Maximum position

## ✍️ Write Your Own Chuck Script

Basic template:

```chuck
// my_robot_script.ck

// Setup OSC connection
OscOut xmit;
xmit.dest("localhost", 5000);

// Function to move a joint
fun void moveJoint(int joint, float position) {
    xmit.start("/robot/joint");
    joint => xmit.add;
    position => xmit.add;
    xmit.send();
}

// Move shoulder to middle
moveJoint(0, 0.5);
1::second => now;

// Move shoulder left
moveJoint(0, 0.3);
1::second => now;

// Move shoulder right
moveJoint(0, 0.7);
1::second => now;
```

Run it:
```bash
chuck my_robot_script.ck
```

## 🎵 OSC Message Format

The Python controller accepts:

### Single Joint Control
```
Address: /robot/joint
Args: <joint_id:int> <position:float>
```

Example in Chuck:
```chuck
xmit.start("/robot/joint");
0 => xmit.add;      // Joint 0 (shoulder_pan)
0.5 => xmit.add;    // Position 0.5 (middle)
xmit.send();
```

### All Joints at Once
```
Address: /robot/all
Args: <pos0> <pos1> <pos2> <pos3> <pos4>
```

Example in Chuck:
```chuck
xmit.start("/robot/all");
0.5 => xmit.add;  // shoulder_pan
0.5 => xmit.add;  // shoulder_lift
0.5 => xmit.add;  // elbow_flex
0.5 => xmit.add;  // wrist_flex
0.5 => xmit.add;  // gripper
xmit.send();
```

## 🎨 Creative Ideas

### 1. Sound-to-Motion Mapping
```chuck
// Map sound frequency to position
SinOsc osc => dac;
while (true) {
    now/second => float t;
    220 + Math.sin(t) * 110 => osc.freq;
    
    // Map frequency to position
    (osc.freq() - 220) / 220 => float normalized;
    moveJoint(0, 0.5 + normalized * 0.3);
    
    50::ms => now;
}
```

### 2. Interactive Control
```chuck
// Use keyboard or MIDI controller
// (requires Chuck's HID or MIDI support)
Hid hi;
// ... map inputs to robot movements
```

### 3. Generative Dance
```chuck
// Random dance movements
while (true) {
    Math.random2f(0.2, 0.8) => float pos;
    Math.random2(0, 4) => int joint;
    
    moveJoint(joint, pos);
    Math.random2f(0.2, 1.0)::second => now;
}
```

## ⚠️ Safety Tips

1. **Start Slow** - Use small movements first
2. **Watch the Robot** - Keep eyes on it while running
3. **Emergency Stop** - Press Ctrl+C in Python terminal
4. **Position Limits** - Stay within 0.2 to 0.8 for safety margin
5. **Smooth Movements** - Avoid sudden jumps in position

## 🐛 Troubleshooting

### Robot not moving
1. Check Python controller is running
2. Verify port is correct
3. Look for error messages in Python terminal

### Jerky movements
1. Reduce update frequency in Chuck
2. Use smooth interpolation (Math.sin)
3. Add delays between commands

### "Connection refused" error
1. Start Python controller first
2. Check OSC port (5000)
3. Verify localhost connection

### Robot moves wrong direction
- Positions are normalized (0-1)
- Check your MIN/MAX from calibration
- Values might be inverted for some joints

## 📊 Monitor Robot State

The Python controller shows:
- Current joint commands
- OSC messages received
- Any errors or warnings

Watch this output to debug your Chuck scripts!

## 🎓 Next Steps

1. **Experiment** with the example scripts
2. **Modify** them to create new behaviors
3. **Write** your own choreography
4. **Combine** multiple movements
5. **Add** sensors or inputs
6. **Create** interactive performances

## 💡 Pro Tips

- **Test in Mock Mode First**: Use `--mock` flag to test without hardware
- **Record Sessions**: Use screen recording to document cool behaviors
- **Start Simple**: One joint at a time before complex choreography
- **Use Functions**: Organize movements into reusable functions
- **Add Timing**: Use `now` to synchronize with music

## 🎊 Have Fun!

You're now controlling a real robot with music programming! The possibilities are endless:
- Robot dances
- Sound sculptures
- Interactive art
- Teaching demonstrations
- Performance pieces

Share what you create! 🤖🎵

---

**Quick Command Reference:**

```bash
# Start robot controller
python 7_robot_controller.py \
    --robot-port /dev/tty.usbmodem5A680101711 \
    --robot-id my_follower_arm

# Run examples (in new terminal)
chuck 8_wave_motion.ck       # Wave motion
chuck 9_dance_sequence.ck    # Dance routine
chuck 10_gripper_beats.ck    # Rhythmic gripper
```
