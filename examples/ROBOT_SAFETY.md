# 🛡️ Robot Safety Guide

## ⚠️ Important: Preventing Robot Falls

Your robot arm can fall and hit the table when:
1. Torque is disabled on disconnect
2. Joints are not properly positioned
3. Commands don't specify all joints

## 🔧 Key Safety Principles

### 1. Always Specify ALL Joints

**❌ BAD - Will cause problems:**
```python
# Only specifying one joint - other joints may lose control!
action = {"shoulder_pan.pos": 0.3}
robot.send_action(action)
```

**✅ GOOD - Always specify all joints:**
```python
# All 5 joints specified - maintains full control
action = {
    "shoulder_pan.pos": 0.3,
    "shoulder_lift.pos": 0.5,
    "elbow_flex.pos": 0.5,
    "wrist_flex.pos": 0.5,
    "gripper.pos": 0.5
}
robot.send_action(action)
```

### 2. Use a Stable Rest Position

Before disconnecting, move to a stable position:

```python
# Stable rest position (won't fall)
stable_pos = {
    "shoulder_pan.pos": 0.5,    # Centered
    "shoulder_lift.pos": 0.6,   # Slightly down
    "elbow_flex.pos": 0.6,      # Bent for support
    "wrist_flex.pos": 0.5,      # Neutral
    "gripper.pos": 0.5          # Half open
}
robot.send_action(stable_pos)
time.sleep(2)  # Wait for movement to complete
```

### 3. Support the Arm When Disconnecting

**Always physically hold or support the robot arm before calling `disconnect()`!**

The disconnect process may disable motor torque, causing the arm to drop.

### 4. Movement Tips

**Small movements are safer:**
```python
# Change positions gradually
current_pos = 0.5
for target in [0.4, 0.3, 0.4, 0.5]:  # Gradual changes
    action = make_full_action(shoulder_pan=target)
    robot.send_action(action)
    time.sleep(0.5)
```

**Keep the arm balanced:**
- Don't extend the arm fully horizontal without support
- Keep elbow bent when shoulder is extended
- Lower shoulder when extending forward

## 🎯 Improved Test Script

Use `test_robot_improved.py` instead of `test_robot_direct.py`:

```bash
python test_robot_improved.py
```

**What it does differently:**
- ✅ Always sends commands for ALL 5 joints
- ✅ Reads current positions first
- ✅ Uses longer delays for movements
- ✅ Moves to stable position before disconnect
- ✅ Waits for user confirmation before disconnect

## 🔄 Updated Controller Scripts

### For Chuck Control (7_robot_controller.py)

The controller already maintains ALL joint positions:

```python
# In control loop - all 5 joints always specified
self.target_positions = [0.5] * 5  # All joints
self.joint_names = ["shoulder_pan", "shoulder_lift", 
                    "elbow_flex", "wrist_flex", "gripper"]

# Every update sends all joints
action = {
    f"{joint}.pos": pos 
    for joint, pos in zip(self.joint_names, self.target_positions)
}
```

### Checking Your Calibration

If shoulder_pan didn't move in test 2, check your calibration:

Your calibration showed:
```
shoulder_pan: MIN=854  POS=2021  MAX=3308
```

This looks normal. The issue was likely not specifying all joints.

## 🎮 Chuck Script Safety

When writing Chuck scripts, remember:

**❌ BAD - Only moves one joint:**
```chuck
fun void moveJoint(int joint, float position) {
    xmit.start("/robot/joint");
    joint => xmit.add;
    position => xmit.add;
    xmit.send();
}
// Problem: Other joints not maintained!
```

**✅ GOOD - Use the controller's background loop:**
The `7_robot_controller.py` maintains all joint positions in a control loop, so single joint commands are safe when using the controller.

## 🛑 Emergency Stop

**If robot starts falling or acting strange:**

1. **In test scripts**: Press `Ctrl+C` in terminal
2. **With Chuck**: Press `Ctrl+C` in the Python controller terminal
3. **Physical**: Hold the arm to prevent damage
4. **Power**: Turn off power supply as last resort

## 📋 Pre-Test Checklist

Before running any robot script:

- [ ] Robot is on stable surface
- [ ] Clear workspace (nothing robot can hit)
- [ ] You can reach emergency stop (keyboard)
- [ ] You're ready to physically support arm if needed
- [ ] Using the improved test scripts

## 🎓 Best Practices

1. **Start slow** - Use longer delays between movements
2. **Test incrementally** - One joint at a time
3. **Use stable positions** - Before any disconnect
4. **Monitor continuously** - Watch the robot while it moves
5. **Support when disconnecting** - Always hold the arm

## 🆘 Troubleshooting Falls

**If your robot fell:**

1. Check for physical damage
2. Verify all joints still move freely
3. Re-run calibration if needed
4. Use improved test script
5. Always specify all joints in actions

---

**Remember: Safety first! The robot is a physical device that can cause damage if not handled properly.** 🛡️
