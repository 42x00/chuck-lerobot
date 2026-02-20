# SO-101 Robot Arm Calibration Guide

## 🎯 Why Calibration is Essential

Calibration is **required** before you can control the robot arm. It:
1. **Sets the middle/zero point** for each joint
2. **Records the full range of motion** (MIN and MAX values) for each joint
3. **Ensures accurate positioning** during teleoperation and training

**You cannot skip calibration** - both leader and follower arms must be calibrated before use.

## 📋 Prerequisites

- ✅ Both robot arms assembled
- ✅ Driver boards powered
- ✅ USB cables connected to Mac
- ✅ Conda environment `lerobot` activated
- ✅ Both arms physically positioned at their midpoint

## 🔍 Step 1: Find Your Robot Ports

On macOS, the ports will be `/dev/tty.usbmodem*`:

```bash
# List all USB devices
ls /dev/tty.usbmodem*
```

You should see output like:
```
/dev/tty.usbmodem5A680101711
/dev/tty.usbmodem5A680101712
```

**Note which port is which:**
- Connect one arm at a time to identify which port is leader vs follower
- Or label them physically
- First connected = first port, second = second port

## 🔧 Step 2: Calibrate Follower Arm (The Robot)

### 2.1 Prepare the Arm Physically

**CRITICAL:** Before running the command, manually position the follower arm so that:
- All 6 joints are at their **midpoint** (middle of their range)
- The arm is in a comfortable "neutral" position
- No joints are at their extreme limits

Example midpoint position:
- **shoulder_pan** (base rotation): Facing forward (0°)
- **shoulder_lift**: ~90° (horizontal)
- **elbow_flex**: ~90° (bent at right angle)
- **wrist_roll**: Straight (0°)
- **wrist_flex**: Neutral (~90°)
- **gripper**: Half open

### 2.2 Run Calibration Command

```bash
# Activate environment
conda activate lerobot

# Run calibration for follower arm
lerobot-calibrate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[YOUR_FOLLOWER_PORT] \
    --robot.id=my_follower_arm
```

Example with actual port:
```bash
lerobot-calibrate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem5A680101711 \
    --robot.id=my_follower_arm
```

### 2.3 Follow the Calibration Process

The program will guide you through:

1. **Confirm Center Position**
   - Verify all joints are at midpoint
   - Press `Enter` to confirm
   - This records the zero/middle position

2. **Move Each Joint Through Full Range**
   - The program will prompt you for each joint
   - **Manually move each joint** slowly:
     - From minimum position (one extreme)
     - Through the middle
     - To maximum position (other extreme)
   - The system records MIN and MAX values
   
3. **Joint Order** (bottom to top):
   - `shoulder_pan` (ID 1): Base rotation
   - `shoulder_lift` (ID 2): Shoulder up/down
   - `elbow_flex` (ID 3): Elbow bend
   - `wrist_roll` (ID 4): Wrist rotation
   - `wrist_flex` (ID 5): Wrist up/down
   - `gripper` (ID 6): Open/close

4. **What the System Records**:
   - Current position when you press Enter = center point
   - Minimum value = lowest angle reached
   - Maximum value = highest angle reached
   - These become the working limits

### 2.4 Calibration Tips

⚠️ **Important Points:**
- Move joints **slowly and smoothly**
- Don't force joints beyond their mechanical limits
- Listen for motor sounds - stop if you hear grinding
- Each joint has physical stops - respect them
- The calibration file is saved to `~/.cache/huggingface/lerobot/calibration/robots/`

## 🎮 Step 3: Calibrate Leader Arm (Controller)

### 3.1 Prepare Leader Arm

Position the leader arm at its midpoint, same as follower arm.

### 3.2 Run Leader Calibration

```bash
lerobot-calibrate \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[YOUR_LEADER_PORT] \
    --teleop.id=my_leader_arm
```

Example:
```bash
lerobot-calibrate \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem5A680101712 \
    --teleop.id=my_leader_arm
```

### 3.3 Follow Same Process

Repeat the same calibration steps as follower arm:
1. Confirm center position
2. Move each joint through full range
3. System records MIN/MAX values

## 🔄 Recalibration

If you need to recalibrate (e.g., joints shifted, poor calibration):

### Delete Old Calibration Files

```bash
# For follower arm
rm -rf ~/.cache/huggingface/lerobot/calibration/robots/my_follower_arm

# For leader arm
rm -rf ~/.cache/huggingface/lerobot/calibration/teleoperators/my_leader_arm

# Or delete all calibrations
rm -rf ~/.cache/huggingface/lerobot/calibration/
```

### Run Calibration Again

Follow Steps 2 and 3 above.

## ✅ Step 4: Verify Calibration

Test that calibration worked:

```bash
python -m lerobot.teleoperate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER_PORT] \
    --robot.id=my_follower_arm \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER_PORT] \
    --teleop.id=my_leader_arm
```

**Expected behavior:**
- Move leader arm joints → follower arm should mimic
- Movements should be smooth and accurate
- No jerky motions or unusual sounds
- Joints should stop at appropriate limits

Press `Ctrl+C` to exit.

## 🎯 Understanding the Calibration Data

The calibration creates a mapping:

```
Joint Position Value → Motor Angle

For each joint:
- Center (0) = Midpoint position you confirmed
- Min (-1) = Lowest position you moved to
- Max (+1) = Highest position you moved to
```

This allows the software to:
- Convert your movements to motor commands
- Ensure movements stay within safe limits
- Provide consistent control across sessions

## 🐛 Troubleshooting

### "Port not found" error
```bash
# Check connections
ls /dev/tty.usbmodem*

# Make sure robot is powered on
# Try different USB port
```

### "Permission denied" error
On some systems (Linux), you may need:
```bash
sudo chmod 666 /dev/tty.usbmodem*
```

On macOS, this usually isn't needed.

### Joints not responding during calibration
1. Check power supply is connected
2. Verify USB cable is secure
3. Make sure you're using correct port
4. Try power cycling the robot
5. Check motor IDs are set correctly

### Calibration seems off / inaccurate
1. Delete calibration files
2. Recalibrate carefully
3. Make sure to move through FULL range for each joint
4. Move slowly to avoid missing positions
5. Ensure center position is truly at midpoint

### Error: "Calibration file already exists"
```bash
# Delete old calibration and start fresh
rm -rf ~/.cache/huggingface/lerobot/calibration/
```

## 📝 Calibration Checklist

Before calibration:
- [ ] Both arms assembled correctly
- [ ] Power supplies connected
- [ ] USB cables connected
- [ ] Conda environment activated
- [ ] Ports identified
- [ ] Arms positioned at midpoint

During calibration:
- [ ] Center position confirmed with Enter
- [ ] Each joint moved through full range
- [ ] Movements were smooth and slow
- [ ] No forcing beyond mechanical limits
- [ ] All 6 joints calibrated for each arm

After calibration:
- [ ] Teleoperation test successful
- [ ] Follower mimics leader accurately
- [ ] No unusual sounds or movements
- [ ] Ready for data collection or Chuck control

## 🎓 Next Steps After Calibration

Once both arms are calibrated:

### 1. Test Manual Teleoperation
```bash
python -m lerobot.teleoperate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER] \
    --robot.id=my_follower_arm \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER] \
    --teleop.id=my_leader_arm
```

### 2. Try Chuck Integration
```bash
# Terminal 1: Start OSC receiver
cd /Users/yikaili/Downloads/chuck_lerobot/examples
python 4_robot_osc_receiver.py \
    --robot-port /dev/tty.usbmodem[FOLLOWER_PORT]

# Terminal 2: Start Chuck controller
chuck 3_chuck_osc_sender.ck
```

### 3. Collect Training Data
See the main guide for data collection commands.

## 📚 Additional Resources

- **Waveshare Wiki**: https://www.waveshare.com/wiki/SO-ARM100/101_Robotic_Arm_Calibration_and_Remote_Control
- **Hiwonder Docs**: https://docs.hiwonder.com/projects/LeRobot/en/latest/
- **LeRobot Docs**: https://huggingface.co/docs/lerobot

## 💡 Pro Tips

1. **Calibrate in Good Lighting** - You need to see joint positions clearly
2. **Take Your Time** - Rushing leads to poor calibration
3. **Document Your Ports** - Label cables so you know which is which
4. **Stable Surface** - Secure arms so they don't tip during calibration
5. **Regular Recalibration** - If joints get bumped or repositioned, recalibrate
6. **Save Calibration Names** - Use consistent IDs across sessions

## ⚠️ Safety Reminders

- Keep hands clear during teleoperation test
- Don't force joints beyond their range
- Power off when not in use
- Monitor motor temperatures during extended use
- Have emergency stop ready (Ctrl+C)

---

**Calibration is the foundation** for all robot control! Take your time and do it carefully. 🎯
