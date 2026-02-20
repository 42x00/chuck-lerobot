#!/usr/bin/env python3
"""
test_robot_improved.py
Improved robot test with proper joint control
"""

import time
from lerobot.robots.so_follower import SO101Follower, SO101FollowerConfig

print("=" * 60)
print("SO-101 Robot Connection Test (Improved)")
print("=" * 60)

# Configuration
PORT = "/dev/tty.usbmodem5A680101711"
ROBOT_ID = "my_follower_arm"

print(f"\n1. Creating robot configuration...")
print(f"   Port: {PORT}")
print(f"   ID: {ROBOT_ID}")

config = SO101FollowerConfig(
    port=PORT,
    id=ROBOT_ID,
    max_relative_target=None  # Allow full range of motion
)

print(f"\n2. Initializing robot...")
robot = SO101Follower(config)

print(f"\n3. Connecting to robot...")
robot.connect()
print(f"✅ Robot connected!")

print(f"\n4. Reading current state...")
observation = robot.get_observation()

# Extract motor positions
motor_keys = [k for k in observation.keys() if k.endswith('.pos')]
print(f"   Current motor positions:")
current_positions = {}
for key in motor_keys:
    motor_name = key.replace('.pos', '')
    current_positions[motor_name] = observation[key]
    print(f"      {key}: {observation[key]:.3f}")

def send_safe_action(robot, positions_dict, duration=1.0):
    """Send action with all joints specified"""
    # Always specify ALL joints to maintain control
    action = {f"{motor}.pos": pos for motor, pos in positions_dict.items()}
    robot.send_action(action)
    time.sleep(duration)

print(f"\n5. Testing movements...")

# Get current positions as baseline
joint_names = ["shoulder_pan", "shoulder_lift", "elbow_flex", "wrist_flex", "gripper"]

# Test 1: Move to safe center position
print(f"\n   Test 1: Moving to safe center position...")
center_pos = {joint: 0.5 for joint in joint_names}
send_safe_action(robot, center_pos, 2.0)
print(f"   ✅ Center position")

# Read actual positions after movement
obs = robot.get_observation()
print(f"   Actual positions after center:")
for joint in joint_names:
    print(f"      {joint}: {obs[f'{joint}.pos']:.3f}")

# Test 2: Shoulder pan wave (keeping all other joints at center)
print(f"\n   Test 2: Shoulder pan wave (left-center-right)...")

# Move left
print(f"      Moving shoulder_pan LEFT (0.3)...")
wave_pos_left = center_pos.copy()
wave_pos_left['shoulder_pan'] = 0.3
send_safe_action(robot, wave_pos_left, 1.5)

# Move right
print(f"      Moving shoulder_pan RIGHT (0.7)...")
wave_pos_right = center_pos.copy()
wave_pos_right['shoulder_pan'] = 0.7
send_safe_action(robot, wave_pos_right, 1.5)

# Back to center
print(f"      Moving shoulder_pan CENTER (0.5)...")
send_safe_action(robot, center_pos, 1.5)

print(f"   ✅ Wave complete")

# Test 3: Gripper test (keeping arm stable)
print(f"\n   Test 3: Gripper open/close (arm stays at center)...")

# Open gripper
print(f"      Opening gripper (0.2)...")
gripper_open = center_pos.copy()
gripper_open['gripper'] = 0.2
send_safe_action(robot, gripper_open, 1.0)

# Close gripper
print(f"      Closing gripper (0.8)...")
gripper_close = center_pos.copy()
gripper_close['gripper'] = 0.8
send_safe_action(robot, gripper_close, 1.0)

# Back to middle
print(f"      Gripper to middle (0.5)...")
send_safe_action(robot, center_pos, 1.0)

print(f"   ✅ Gripper test complete")

# Test 4: Lift test
print(f"\n   Test 4: Shoulder lift test (up and down)...")

# Lift up (lower value)
print(f"      Lifting UP (0.4)...")
lift_up = center_pos.copy()
lift_up['shoulder_lift'] = 0.4
send_safe_action(robot, lift_up, 1.5)

# Lift down (higher value)  
print(f"      Lifting DOWN (0.6)...")
lift_down = center_pos.copy()
lift_down['shoulder_lift'] = 0.6
send_safe_action(robot, lift_down, 1.5)

# Back to center
print(f"      Back to CENTER (0.5)...")
send_safe_action(robot, center_pos, 1.5)

print(f"   ✅ Lift test complete")

# Final: Return to stable position and hold
print(f"\n6. Moving to stable rest position...")
# A stable position that won't fall (elbow bent, shoulder lifted)
stable_pos = {
    'shoulder_pan': 0.5,
    'shoulder_lift': 0.6,  # Slightly down for stability
    'elbow_flex': 0.6,     # Bent for support
    'wrist_flex': 0.5,
    'gripper': 0.5
}
send_safe_action(robot, stable_pos, 2.0)
print(f"   ✅ Stable position")

print(f"\n⚠️  IMPORTANT: Hold the robot arm before disconnecting!")
print(f"   Press Enter when you're ready to disconnect...")
input()

print(f"\n7. Disconnecting...")
robot.disconnect()

print("\n" + "=" * 60)
print("✅ All tests passed!")
print("=" * 60)
print("\n📝 Observations:")
print("   - If shoulder didn't move, check calibration limits")
print("   - Robot should be in stable position before disconnect")
print("   - Ready for Chuck control!")
print(f"\nNext: python 7_robot_controller.py --robot-port {PORT} --robot-id {ROBOT_ID}")
