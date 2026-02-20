# SO-101 Robot Arm + Chuck Integration Project

Control your Hugging Face SO-101 robot arm using Chuck music programming language!

## 📚 Documentation Index

### Getting Started
1. **[QUICKSTART.md](QUICKSTART.md)** - 5-minute quick start guide
2. **[SETUP_COMPLETE.md](SETUP_COMPLETE.md)** - Installation status & what's ready

### Calibration (IMPORTANT - Read This First!)
3. **[CALIBRATION_GUIDE.md](CALIBRATION_GUIDE.md)** ⭐ - Complete calibration walkthrough
4. **[CALIBRATION_QUICK_REFERENCE.md](CALIBRATION_QUICK_REFERENCE.md)** - Quick reference card

### Complete Guides
5. **[SO101_CHUCK_GUIDE.md](SO101_CHUCK_GUIDE.md)** - Full integration guide
6. **[COMMANDS_CHEATSHEET.md](COMMANDS_CHEATSHEET.md)** - Command reference

### Examples
7. **[examples/START_HERE.md](examples/START_HERE.md)** - Quick start with Chuck + Robot
8. **[examples/ADVANCED_EXAMPLES.md](examples/ADVANCED_EXAMPLES.md)** - Creative & experimental examples
9. **[examples/README.md](examples/README.md)** - All example scripts explained

## 🎯 What This Project Does

This project lets you:
- 🤖 Control SO-101 robot arm from your Mac
- 🎵 Use Chuck music programming to drive robot movements
- 🔄 Real-time OSC communication between Chuck and Python
- 🎨 Create audio-visual robotic performances
- 📊 Collect training data for AI models

## ⚡ Quick Start (After Reading Calibration Guide!)

### Step 1: Calibrate Your Robot (REQUIRED!)

```bash
cd /Users/yikaili/Downloads/chuck_lerobot/examples
conda activate lerobot

# Run interactive calibration helper
python 6_calibrate_helper.py
```

**OR follow the manual process in [CALIBRATION_GUIDE.md](CALIBRATION_GUIDE.md)**

### Step 2: Test Integration

```bash
# Terminal 1: Start robot controller
python 4_robot_osc_receiver.py --mock

# Terminal 2: Start Chuck
chuck 3_chuck_osc_sender.ck
```

### Step 3: Explore Examples

```bash
chuck 1_hello_chuck.ck        # Hello world with sound
chuck 2_musical_scale.ck      # Musical scale
```

## 📋 Key Concepts You Need to Know

### 1. Calibration is MANDATORY

Before you can control the robot:
- ✅ Position arms at **midpoint** (all joints centered)
- ✅ Run calibration command
- ✅ Confirm center position (press Enter)
- ✅ Move each joint through **full range of motion**
- ✅ System records MIN/MAX values

**Why?** Calibration:
- Sets the zero/middle reference point
- Records safe operating limits
- Enables accurate position control

### 2. Two Arms Required

- **Follower Arm** = The robot (does the work)
- **Leader Arm** = The controller (you move this)

Both must be calibrated separately!

### 3. Port Identification

On macOS:
```bash
ls /dev/tty.usbmodem*
```

First connected = `/dev/tty.usbmodem5A680101711`
Second connected = `/dev/tty.usbmodem5A680101712`

### 4. Joint Names (Bottom to Top)

1. `shoulder_pan` - Base rotation
2. `shoulder_lift` - Shoulder up/down
3. `elbow_flex` - Elbow bend
4. `wrist_roll` - Wrist rotation
5. `wrist_flex` - Wrist up/down
6. `gripper` - Open/close

## 🛠️ Installation Status

✅ **Environment**: `lerobot` conda environment with Python 3.10
✅ **LeRobot**: v0.4.4 with Feetech motor support
✅ **Chuck**: v1.5.5.5 installed at `/usr/local/bin/chuck`
✅ **python-osc**: Installed for Chuck ↔ Python communication
✅ **Robot Detected**: `/dev/tty.usbmodem5A680101711`

## 📁 Project Structure

```
chuck_lerobot/
├── README.md                          # This file
├── QUICKSTART.md                      # Quick start guide
├── SETUP_COMPLETE.md                  # Setup status
├── SO101_CHUCK_GUIDE.md              # Complete integration guide
├── CALIBRATION_GUIDE.md              # ⭐ Detailed calibration guide
├── CALIBRATION_QUICK_REFERENCE.md    # Quick calibration reference
├── COMMANDS_CHEATSHEET.md            # Command reference
├── lerobot/                          # LeRobot source code
└── examples/                         # Example scripts
    ├── README.md                     # Examples documentation
    ├── 1_hello_chuck.ck             # Chuck hello world
    ├── 2_musical_scale.ck           # Musical scale
    ├── 3_chuck_osc_sender.ck        # OSC robot controller
    ├── 4_robot_osc_receiver.py      # Python OSC receiver
    ├── 5_test_robot_connection.py   # System test
    └── 6_calibrate_helper.py        # Interactive calibration
```

## 🎓 Learning Path

### For Complete Beginners

1. Read **CALIBRATION_GUIDE.md** (understand why calibration matters)
2. Read **QUICKSTART.md** (understand the workflow)
3. Run **6_calibrate_helper.py** (calibrate your robot)
4. Try Chuck examples (1_hello_chuck.ck, 2_musical_scale.ck)
5. Test OSC integration (examples 3 & 4)

### For Experienced Users

1. **CALIBRATION_QUICK_REFERENCE.md** - Quick calibration
2. **COMMANDS_CHEATSHEET.md** - Command reference
3. **examples/README.md** - Jump into examples
4. **SO101_CHUCK_GUIDE.md** - Deep dive into integration

## 🔑 Important Commands

### Calibration
```bash
# Interactive helper (recommended)
python examples/6_calibrate_helper.py

# Manual calibration
lerobot-calibrate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[PORT] \
    --robot.id=my_follower_arm
```

### Test Teleoperation
```bash
python -m lerobot.teleoperate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER] \
    --robot.id=my_follower_arm \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER] \
    --teleop.id=my_leader_arm
```

### Chuck Integration
```bash
# Terminal 1
python examples/4_robot_osc_receiver.py --mock

# Terminal 2
chuck examples/3_chuck_osc_sender.ck
```

## ⚠️ Critical Points

1. **ALWAYS calibrate before first use**
2. **Use consistent IDs** (`my_follower_arm`, `my_leader_arm`)
3. **Move joints slowly** during calibration
4. **Don't force** beyond mechanical limits
5. **Test without hardware first** (use `--mock` mode)

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| Robot not found | Check USB, verify power, run `ls /dev/tty.usbmodem*` |
| Calibration error | Delete `~/.cache/huggingface/lerobot/calibration/` and recalibrate |
| Inaccurate motion | Recalibrate, ensure full range for each joint |
| Chuck not found | Install: `brew install chuck` |
| Import errors | Activate conda: `conda activate lerobot` |

See **CALIBRATION_GUIDE.md** for detailed troubleshooting.

## 🎯 Project Ideas

- **Musical Robot Dance** - Map musical notes to joint positions
- **Sound Painter** - Control robot with audio input
- **Rhythmic Tasks** - Synchronize movements with beats
- **Sonification** - Generate music from robot movements
- **Interactive Performance** - Real-time audio-visual art

## 📖 External Resources

- **LeRobot**: https://huggingface.co/docs/lerobot
- **LeRobot GitHub**: https://github.com/huggingface/lerobot
- **Chuck Docs**: https://chuck.cs.princeton.edu/doc/
- **Chuck WebIDE**: https://chuck.cs.princeton.edu/webchuck/ide/
- **Waveshare Wiki**: https://www.waveshare.com/wiki/SO-ARM100/101_Robotic_Arm_Calibration_and_Remote_Control
- **Hiwonder Docs**: https://docs.hiwonder.com/projects/LeRobot/en/latest/

## 🤝 Support

For questions and issues:
1. Check the appropriate documentation file
2. Run system test: `python examples/5_test_robot_connection.py`
3. Consult external resources above

## ⚡ Quick Tests

Verify everything works:

```bash
# Test 1: Chuck
chuck --version

# Test 2: Environment
conda activate lerobot && python --version

# Test 3: Robot detected
ls /dev/tty.usbmodem*

# Test 4: LeRobot
python -c "import lerobot; print(lerobot.__version__)"

# Test 5: System check
python examples/5_test_robot_connection.py

# Test 6: Chuck sound
chuck examples/1_hello_chuck.ck
```

## 🎉 Ready to Start!

Your environment is set up and ready. The most important next step:

👉 **Read [CALIBRATION_GUIDE.md](CALIBRATION_GUIDE.md) and calibrate your robot!**

Then explore the examples and have fun creating with sound and robotics! 🤖🎵

---

**Remember:** Calibration quality = Control accuracy. Take your time! ⏱️
