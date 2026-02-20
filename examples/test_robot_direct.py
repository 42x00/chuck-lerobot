#!/usr/bin/env python3
"""
test_robot_direct.py
Simple test to verify robot connection and control
"""

import time
from lerobot.robots.so_follower import SO101Follower, SO101FollowerConfig

print("=" * 60)
print("SO-101 Robot Connection Test")
print("=" * 60)

# Configuration
PORT = "/dev/tty.usbmodem5A680101711"
ROBOT_ID = "my_follower_arm"

print(f"\n1. Creating robot configuration...")
print(f"   Port: {PORT}")
print(f"   ID: {ROBOT_ID}")

config = SO101FollowerConfig(
    port=PORT,
    id=ROBOT_ID
)

print(f"\n2. Initializing robot...")
robot = SO101Follower(config)

print(f"\n3. Connecting to robot...")
robot.connect()
print(f"✅ Robot connected!")

print(f"\n4. Reading current state...")
observation = robot.get_observation()
print(f"   Observation keys: {list(observation.keys())}")

# Extract motor positions
motor_keys = [k for k in observation.keys() if k.endswith('.pos')]
print(f"   Motor positions:")
for key in motor_keys:
    print(f"      {key}: {observation[key]:.3f}")

print(f"\n5. Testing simple movements...")

# Define joint names
joint_names = ["shoulder_pan", "shoulder_lift", "elbow_flex", "wrist_flex", "gripper"]

# Test 1: Move to center
print(f"\n   Test 1: Moving all joints to center (0.5)...")
action = {f"{joint}.pos": 0.5 for joint in joint_names}
robot.send_action(action)
time.sleep(2)
print(f"   ✅ Center position")

# Test 2: Small wave with shoulder
print(f"\n   Test 2: Small wave with shoulder_pan...")
for pos in [0.4, 0.6, 0.5]:
    action = {
        "shoulder_pan.pos": pos,
        "shoulder_lift.pos": 0.5,
        "elbow_flex.pos": 0.5,
        "wrist_flex.pos": 0.5,
        "gripper.pos": 0.5
    }
    robot.send_action(action)
    print(f"      Position: {pos}")
    time.sleep(1)

print(f"   ✅ Wave complete")

# Test 3: Gripper open/close
print(f"\n   Test 3: Gripper open/close...")
for pos in [0.2, 0.8, 0.5]:
    action = {
        "shoulder_pan.pos": 0.5,
        "shoulder_lift.pos": 0.5,
        "elbow_flex.pos": 0.5,
        "wrist_flex.pos": 0.5,
        "gripper.pos": pos
    }
    robot.send_action(action)
    print(f"      Gripper: {pos}")
    time.sleep(1)

print(f"   ✅ Gripper test complete")

print(f"\n6. Returning to center...")
action = {f"{joint}.pos": 0.5 for joint in joint_names}
robot.send_action(action)
time.sleep(1)

print(f"\n7. Disconnecting...")
robot.disconnect()

print("\n" + "=" * 60)
print("✅ All tests passed!")
print("=" * 60)
print("\nYour robot is ready to use with Chuck!")
print("Run: python 7_robot_controller.py --robot-port", PORT, "--robot-id", ROBOT_ID)
