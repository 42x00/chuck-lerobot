# SO-101 Robot + Chuck Examples

This folder contains example scripts for controlling your SO-101 robot arm using Chuck music programming language.

## Prerequisites

✅ Conda environment `lerobot` created and activated
✅ LeRobot installed with Feetech support
✅ Chuck installed (`/usr/local/bin/chuck`)
✅ python-osc library installed
✅ Robot connected to Mac via USB

## Quick Test

Run the connection test to verify your setup:

```bash
conda activate lerobot
python 5_test_robot_connection.py
```

## Example Files

### Chuck Examples (Music Programming)

1. **`1_hello_chuck.ck`** - Hello World with sound
   ```bash
   chuck 1_hello_chuck.ck
   ```
   Basic ChucK program that prints to console and plays a tone.

2. **`2_musical_scale.ck`** - Play a C major scale
   ```bash
   chuck 2_musical_scale.ck
   ```
   Demonstrates musical note generation and MIDI-to-frequency conversion.

3. **`3_chuck_osc_sender.ck`** - Send robot commands via OSC
   ```bash
   chuck 3_chuck_osc_sender.ck
   ```
   Generates smooth sinusoidal motion commands and sends them to Python controller.

### Python Examples (Robot Control)

4. **`4_robot_osc_receiver.py`** - Receive OSC and control robot
   ```bash
   # Mock mode (no hardware required)
   python 4_robot_osc_receiver.py --mock
   
   # Real robot mode (requires calibrated hardware)
   python 4_robot_osc_receiver.py --robot-port /dev/tty.usbmodem5A680101711
   ```
   Listens for OSC messages from ChucK and translates them to robot commands.

5. **`5_test_robot_connection.py`** - System check script
   ```bash
   python 5_test_robot_connection.py
   ```
   Verifies your setup and provides next steps.

## Complete Workflow

### 1. Test Chuck

First, verify ChucK is working:

```bash
cd /Users/yikaili/Downloads/chuck_lerobot/examples
chuck 1_hello_chuck.ck
```

You should hear a tone for 2 seconds.

### 2. Test OSC Communication (Mock Mode)

Open two terminal windows.

**Terminal 1** - Start Python OSC receiver:
```bash
conda activate lerobot
python 4_robot_osc_receiver.py --mock
```

**Terminal 2** - Start ChucK OSC sender:
```bash
chuck 3_chuck_osc_sender.ck
```

You should see position values being sent/received and hear a tone that varies with the motion.

### 3. Robot Calibration (Real Hardware)

Once you have both leader and follower arms connected:

```bash
# Find your robot ports
ls /dev/tty.usbmodem*

# Calibrate follower arm
lerobot-calibrate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER_PORT] \
    --robot.id=my_follower_arm

# Calibrate leader arm  
lerobot-calibrate \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER_PORT] \
    --teleop.id=my_leader_arm
```

### 4. Test Basic Teleoperation

Test manual control without Chuck:

```bash
python -m lerobot.teleoperate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER_PORT] \
    --robot.id=my_follower_arm \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER_PORT] \
    --teleop.id=my_leader_arm
```

Move the leader arm and verify the follower arm mimics the motion.

### 5. Chuck-Controlled Robot (Real Hardware)

Update `4_robot_osc_receiver.py` to use the real robot:

```python
# In 4_robot_osc_receiver.py, uncomment and update:
from lerobot.common.robot_devices.robots.so101 import So101Robot
robot = So101Robot(
    robot_type="so101_follower", 
    port="/dev/tty.usbmodem[YOUR_PORT]"
)
```

Then run both scripts as in step 2 (but without `--mock`).

## Integration Patterns

### Pattern 1: Music-Driven Motion

Chuck generates musical patterns that control robot movements:
- Different notes = different joint positions
- Rhythm controls timing
- Harmony controls multiple joints

### Pattern 2: Sonification

Robot performs tasks while Chuck generates sound based on robot state:
- Joint angles → frequencies
- Velocities → volumes
- Forces → timbres

### Pattern 3: Interactive Performance

Real-time audio input controls robot:
- Microphone → audio analysis → robot motion
- Combine with sensors for feedback

## Troubleshooting

### "No USB modem devices found"
- Ensure robot is connected via USB
- Check cable is properly seated
- Try a different USB port
- Verify robot is powered on

### "OSC messages not received"
- Check firewall settings
- Ensure Python receiver is running before ChucK sender
- Verify port 5000 is not in use: `lsof -i :5000`

### "Robot not responding"
- Verify calibration was completed
- Check robot motors are powered
- Ensure correct port is specified
- Try power cycling the robot

### "Chuck: command not found"
- Install Chuck: `brew install chuck`
- Or download from: https://chuck.cs.princeton.edu/

## Next Steps

1. **Explore Chuck Features**
   - Try different oscillators (SawOsc, TriOsc, SqrOsc)
   - Add envelopes and filters
   - Implement rhythm patterns

2. **Advanced Robot Control**
   - Control multiple joints simultaneously
   - Implement smooth trajectories
   - Add collision avoidance

3. **Create Interactive Performances**
   - Combine multiple sensors
   - Add visual feedback with Rerun
   - Record and playback sequences

## Resources

- **Chuck Documentation**: https://chuck.cs.princeton.edu/doc/
- **LeRobot Docs**: https://huggingface.co/docs/lerobot
- **Main Guide**: See `SO101_CHUCK_GUIDE.md` in parent folder
- **OSC Tutorial**: https://opensoundcontrol.stanford.edu/

## Safety Notes

⚠️ **Important Safety Guidelines:**
- Keep hands clear of robot during operation
- Start with slow, small movements
- Have emergency stop ready (Ctrl+C)
- Ensure workspace is clear of obstacles
- Monitor robot temperature during extended use
