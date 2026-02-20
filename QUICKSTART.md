# SO-101 + Chuck Quick Start Guide

## 🎯 What You Have Now

- ✅ Conda environment `lerobot` with Python 3.10
- ✅ LeRobot framework installed
- ✅ Chuck programming language installed
- ✅ Robot detected at `/dev/tty.usbmodem5A680101711`
- ✅ Example scripts ready to use

## 🚀 Get Started in 5 Minutes

### Step 1: Test Chuck (30 seconds)

Open terminal and run:

```bash
cd /Users/yikaili/Downloads/chuck_lerobot/examples
chuck 1_hello_chuck.ck
```

You should hear a 440Hz tone for 2 seconds.

### Step 2: Try the Musical Scale (30 seconds)

```bash
chuck 2_musical_scale.ck
```

Listen to a C major scale being played.

### Step 3: Test OSC Integration (2 minutes)

**Open TWO terminal windows side by side**

**Terminal 1 (Python):**
```bash
cd /Users/yikaili/Downloads/chuck_lerobot/examples
conda activate lerobot
python 4_robot_osc_receiver.py --mock
```

**Terminal 2 (Chuck):**
```bash
cd /Users/yikaili/Downloads/chuck_lerobot/examples
chuck 3_chuck_osc_sender.ck
```

Watch the position values being sent from Chuck to Python!
Press `Ctrl+C` in both terminals to stop.

## 📚 What's Next?

### For Robot Hardware Setup:

If you have both leader and follower arms connected:

1. **Find Your Ports:**
   ```bash
   ls /dev/tty.usbmodem*
   ```
   You should see two ports (one for each arm).

2. **Calibrate Follower Arm:**
   ```bash
   conda activate lerobot
   lerobot-calibrate \
       --robot.type=so101_follower \
       --robot.port=/dev/tty.usbmodem[FOLLOWER_PORT] \
       --robot.id=my_follower_arm
   ```

3. **Calibrate Leader Arm:**
   ```bash
   lerobot-calibrate \
       --teleop.type=so101_leader \
       --teleop.port=/dev/tty.usbmodem[LEADER_PORT] \
       --teleop.id=my_leader_arm
   ```

4. **Test Manual Control:**
   ```bash
   python -m lerobot.teleoperate \
       --robot.type=so101_follower \
       --robot.port=/dev/tty.usbmodem[FOLLOWER_PORT] \
       --robot.id=my_follower_arm \
       --teleop.type=so101_leader \
       --teleop.port=/dev/tty.usbmodem[LEADER_PORT] \
       --teleop.id=my_leader_arm
   ```

### For Learning Chuck:

1. **Read the Chuck Basics** in `SO101_CHUCK_GUIDE.md`
2. **Try WebChucK IDE**: https://chuck.cs.princeton.edu/webchuck/ide/
3. **Explore Examples**: See `examples/README.md`

### For Integration:

Check out the patterns in `examples/README.md`:
- Music-driven robot motion
- Robot sonification
- Interactive performances

## 📖 Documentation

- **Complete Guide**: `SO101_CHUCK_GUIDE.md`
- **Examples Guide**: `examples/README.md`
- **Test Script**: Run `python examples/5_test_robot_connection.py`

## 🆘 Need Help?

1. **System Check:**
   ```bash
   conda activate lerobot
   python examples/5_test_robot_connection.py
   ```

2. **Common Issues:**
   - If robot not found: Check USB connection
   - If Chuck not working: Verify installation with `chuck --version`
   - If OSC not working: Check firewall settings

3. **Resources:**
   - LeRobot: https://huggingface.co/docs/lerobot
   - Chuck: https://chuck.cs.princeton.edu/doc/
   - Hiwonder Docs: https://docs.hiwonder.com/projects/LeRobot/

## 🎵 Fun First Project Ideas

1. **Musical Robot Dance**
   - Use Chuck to play a melody
   - Map notes to joint positions
   - Create a synchronized performance

2. **Sound Painter**
   - Control robot with audio input
   - Different sounds = different movements
   - Record and playback

3. **Rhythmic Gripper**
   - Open/close gripper to a beat
   - Vary timing with musical patterns
   - Add sound effects

Have fun exploring!
