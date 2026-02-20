# SO-101 Calibration Quick Reference Card

## 🚀 Ultra-Quick Start

```bash
# 1. Find ports
ls /dev/tty.usbmodem*

# 2. Activate environment
conda activate lerobot

# 3. Position arms at MIDPOINT (all joints at center)

# 4. Calibrate follower
lerobot-calibrate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[PORT] \
    --robot.id=my_follower_arm

# 5. Calibrate leader
lerobot-calibrate \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[PORT] \
    --teleop.id=my_leader_arm
```

## 📐 Joint Midpoint Positions

Visual guide for positioning arms before calibration:

```
     FOLLOWER ARM MIDPOINT POSITION
     ================================

        gripper (ID 6)
         ↓ (half open)
        ===  
         |
    wrist_flex (ID 5)
         | (neutral ~90°)
         |
    wrist_roll (ID 4)  
         | (straight, 0°)
         |
    elbow_flex (ID 3)
         ⌐ (bent ~90°)
        /
       /
shoulder_lift (ID 2)
      | (horizontal ~90°)
      |
   ========  ← shoulder_pan (ID 1)
   [BASE]      (forward, 0°)
```

### Midpoint Checklist

When positioning at midpoint:
- ✅ Base facing forward (not rotated)
- ✅ Shoulder at ~90° (arm horizontal)
- ✅ Elbow bent at ~90° (right angle)
- ✅ Wrist straight (not rolled)
- ✅ Wrist at neutral ~90°
- ✅ Gripper half-open

## 📊 Calibration Process Flow

```
START
  ↓
┌─────────────────────────┐
│ 1. Position at Midpoint │
└─────────────────────────┘
  ↓
┌─────────────────────────┐
│ 2. Run Calibrate Command│
└─────────────────────────┘
  ↓
┌─────────────────────────┐
│ 3. Press Enter          │
│    (Confirms center)    │
└─────────────────────────┘
  ↓
┌─────────────────────────┐
│ FOR EACH JOINT (1-6):   │
│                         │
│  a) Move to MIN         │
│     (one extreme)       │
│                         │
│  b) Move through middle │
│                         │
│  c) Move to MAX         │
│     (other extreme)     │
│                         │
│  System records range   │
└─────────────────────────┘
  ↓
┌─────────────────────────┐
│ Calibration Complete!   │
│ File saved to cache     │
└─────────────────────────┘
  ↓
DONE
```

## 🎯 Joint Range Examples

For each joint during calibration:

**Shoulder Pan (Base Rotation):**
```
MIN ← CENTER → MAX
-90°    0°    +90°
```

**Shoulder Lift:**
```
MIN    CENTER    MAX
 ↑       →       ↓
up    horizontal down
```

**Elbow:**
```
MIN      CENTER      MAX
straight  ~90° bend  fully bent
  |         ⌐          ⌐⌐
```

## ⚡ Common Port Assignments (macOS)

First arm connected:
- Port: `/dev/tty.usbmodem5A680101711`

Second arm connected:
- Port: `/dev/tty.usbmodem5A680101712`

Your actual ports may differ - always check with `ls /dev/tty.usbmodem*`

## 🔄 Recalibration Command

```bash
# Delete old calibration
rm -rf ~/.cache/huggingface/lerobot/calibration/

# Then recalibrate both arms
```

## ✅ Test Calibration

```bash
python -m lerobot.teleoperate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER] \
    --robot.id=my_follower_arm \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER] \
    --teleop.id=my_leader_arm
```

Move leader arm → follower should follow exactly!

## 🚨 Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| Port not found | Check USB connection, power on robot |
| Permission denied | Usually not needed on macOS |
| Joint not moving | Check power, verify port, check motor IDs |
| Inaccurate movement | Delete calibration, recalibrate carefully |
| Already calibrated error | Delete `~/.cache/huggingface/lerobot/calibration/` |

## 📝 Remember These IDs

Your calibration uses these names:
- **Follower**: `my_follower_arm`
- **Leader**: `my_leader_arm`

**IMPORTANT:** Use the same IDs in all future commands!

## 🎓 After Calibration

✅ Calibration complete? Now you can:
1. Test manual teleoperation
2. Use Chuck to control robot
3. Collect training data
4. Train AI models

See `CALIBRATION_GUIDE.md` for complete details!

---

**💡 Pro Tip:** Calibration quality = Control accuracy. Take your time! ⏱️
