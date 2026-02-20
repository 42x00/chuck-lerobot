# 🚀 Start Here - Control Your Robot with Chuck!

## Your Robot is Calibrated! Now Let's Move It! 🎉

Follow these simple steps to get your robot moving with Chuck.

## Step 1: Test Robot Connection (Recommended)

First, let's make sure everything works with a simple test:

```bash
cd /Users/yikaili/Downloads/chuck_lerobot/examples
conda activate lerobot

python test_with_degrees.py
```

**What it does:**
- Connects to your robot
- Moves all joints to center (0 degrees)
- Tests shoulder pan rotation (±30°)
- Tests gripper open/close
- Moves to safe position before disconnect

If this works, you're ready for Chuck! ✅

## Step 2: Start the Robot Controller

Open **Terminal 1** and run:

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

## Step 3: Run Chuck Example

Open **Terminal 2** (new window) and run:

```bash
cd /Users/yikaili/Downloads/chuck_lerobot/examples

# Simple wave motion (recommended first)
chuck 11_wave_degrees.ck
```

**Your robot should start moving!** 🤖🎵

## 🎭 Try These Examples

### Example 1: Wave Motion (Easiest)
```bash
chuck 11_wave_degrees.ck
```
- Smooth ±40° wave motion
- Shoulder pan rotates left/right
- Press Ctrl+C to stop

### Example 2: Dance Sequence (Most Impressive)
```bash
chuck 12_dance_degrees.ck
```
- 5-part choreographed routine
- Multiple joints moving
- With music!
- Runs automatically and stops

### Example 3: Gripper Music (Most Fun)
```bash
chuck 13_gripper_music.ck
```
- Rhythmic gripper control
- Opens/closes to drum beat
- 120 BPM
- Press Ctrl+C to stop

## 🎯 Your Joints

The robot has 5 controllable joints:

```
Joint 0: shoulder_pan   - Base rotation (left/right)
Joint 1: shoulder_lift  - Shoulder (up/down)
Joint 2: elbow_flex     - Elbow (bend)
Joint 3: wrist_flex     - Wrist (up/down)
Joint 4: gripper        - Gripper (open/close)
```

**Position values:**
- Joints 0-3: **DEGREES** from -90° to +90° (0° = center)
- Joint 4 (gripper): **PERCENTAGE** from 0 to 100 (50 = half open)

## ✍️ Write Your Own Chuck Script

Create `my_movement.ck`:

```chuck
// Setup OSC
OscOut xmit;
xmit.dest("localhost", 5000);

// Function to move a joint
fun void moveJoint(int joint, float value) {
    xmit.start("/robot/joint");
    joint => xmit.add;
    value => xmit.add;
    xmit.send();
}

<<< "My robot movement!" >>>;

// Move shoulder pan left (-30 degrees)
moveJoint(0, -30.0);
1::second => now;

// Move shoulder pan right (+30 degrees)
moveJoint(0, 30.0);
1::second => now;

// Back to center (0 degrees)
moveJoint(0, 0.0);
1::second => now;

// Close gripper (80%)
moveJoint(4, 80.0);
1::second => now;

// Open gripper (20%)
moveJoint(4, 20.0);
1::second => now;

<<< "Done!" >>>;
```

Run it:
```bash
chuck my_movement.ck
```

## 🐛 Troubleshooting

### "ModuleNotFoundError: No module named 'lerobot.common'"
✅ **FIXED!** The script has been updated with correct imports.

### Robot not moving
1. Check Python controller is running in Terminal 1
2. Look for error messages
3. Verify robot port is correct
4. Make sure calibration was completed

### Jerky movements
- Normal! The examples use simple motion
- For smoother motion, use `Math.sin()` for interpolation
- Reduce update frequency if needed

### Connection refused
1. Start Python controller (Terminal 1) first
2. Then run Chuck script (Terminal 2)
3. Check both are using localhost:5000

## 🎓 Next Steps

1. **Test** with the provided examples
2. **Modify** the examples to create new behaviors
3. **Write** your own Chuck scripts
4. **Combine** movements with music
5. **Share** what you create!

## 📚 More Info

- **RUN_ROBOT_WITH_CHUCK.md** - Complete guide with examples
- **CALIBRATION_GUIDE.md** - If you need to recalibrate
- **SO101_CHUCK_GUIDE.md** - Full integration documentation

## 🎊 Have Fun!

You're now controlling a real robot with music programming! 🤖🎵

---

**Quick Commands:**

```bash
# Terminal 1: Start controller
python 7_robot_controller.py \
    --robot-port /dev/tty.usbmodem5A680101711 \
    --robot-id my_follower_arm

# Terminal 2: Run Chuck (pick one)
chuck 11_wave_degrees.ck       # Simple wave ±40°
chuck 12_dance_degrees.ck      # Full 5-part dance
chuck 13_gripper_music.ck      # Rhythmic gripper
```
