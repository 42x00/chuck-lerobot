#!/usr/bin/env python3
"""
test_with_degrees.py
Test robot with degree values instead of 0-1 normalized
"""

import time
from lerobot.robots.so_follower import SO101Follower, SO101FollowerConfig

print("=" * 60)
print("SO-101 Robot Test - Using DEGREES")
print("=" * 60)

PORT = "/dev/tty.usbmodem5A680101711"
ROBOT_ID = "my_follower_arm"

print(f"\n1. Creating robot configuration...")
config = SO101FollowerConfig(
    port=PORT,
    id=ROBOT_ID,
    max_relative_target=None,
    use_degrees=True  # Explicitly using degrees
)

print(f"\n2. Connecting...")
robot = SO101Follower(config)
robot.connect()
print(f"✅ Connected!")

print(f"\n3. Reading current positions...")
obs = robot.get_observation()
for key in sorted(obs.keys()):
    if key.endswith('.pos'):
        print(f"   {key}: {obs[key]:.2f}")

print(f"\n4. Testing with DEGREE values...")

# Test: Move to 0 degrees (center)
print(f"\n   Test 1: All joints to 0 degrees (center)...")
action = {
    "shoulder_pan.pos": 0.0,
    "shoulder_lift.pos": 0.0,
    "elbow_flex.pos": 0.0,
    "wrist_flex.pos": 0.0,
    "gripper.pos": 50.0  # Gripper uses 0-100 range
}
robot.send_action(action)
time.sleep(3)
print(f"   ✅ Sent 0 degrees")

# Read positions after
obs = robot.get_observation()
print(f"   Positions after 0°:")
for key in sorted(obs.keys()):
    if key.endswith('.pos'):
        print(f"      {key}: {obs[key]:.2f}°")

# Test: shoulder_pan to -30 degrees (left)
print(f"\n   Test 2: Shoulder pan to -30 degrees (LEFT)...")
action = {
    "shoulder_pan.pos": -30.0,
    "shoulder_lift.pos": 0.0,
    "elbow_flex.pos": 0.0,
    "wrist_flex.pos": 0.0,
    "gripper.pos": 50.0
}
robot.send_action(action)
time.sleep(2)
print(f"   ✅ Should be at -30°")

obs = robot.get_observation()
print(f"   shoulder_pan actual: {obs['shoulder_pan.pos']:.2f}°")

# Test: shoulder_pan to +30 degrees (right)
print(f"\n   Test 3: Shoulder pan to +30 degrees (RIGHT)...")
action = {
    "shoulder_pan.pos": 30.0,
    "shoulder_lift.pos": 0.0,
    "elbow_flex.pos": 0.0,
    "wrist_flex.pos": 0.0,
    "gripper.pos": 50.0
}
robot.send_action(action)
time.sleep(2)
print(f"   ✅ Should be at +30°")

obs = robot.get_observation()
print(f"   shoulder_pan actual: {obs['shoulder_pan.pos']:.2f}°")

# Test: Back to center
print(f"\n   Test 4: Back to center (0°)...")
action = {
    "shoulder_pan.pos": 0.0,
    "shoulder_lift.pos": 0.0,
    "elbow_flex.pos": 0.0,
    "wrist_flex.pos": 0.0,
    "gripper.pos": 50.0
}
robot.send_action(action)
time.sleep(2)

print(f"\n5. Moving to stable position before disconnect...")
stable_action = {
    "shoulder_pan.pos": 0.0,
    "shoulder_lift.pos": -20.0,  # Lift up slightly
    "elbow_flex.pos": 45.0,      # Bend elbow for stability
    "wrist_flex.pos": 0.0,
    "gripper.pos": 50.0
}
robot.send_action(stable_action)
time.sleep(2)

print(f"\n⚠️  Please hold the robot arm now!")
print(f"Press Enter to disconnect...")
input()

print(f"\n6. Disconnecting...")
robot.disconnect()

print("\n" + "=" * 60)
print("✅ Test complete!")
print("=" * 60)
print("\nKey findings:")
print("   - Robot uses DEGREES for position values")
print("   - Range is approximately -180° to +180° (or similar)")
print("   - Gripper uses 0-100 range")
print("   - Always specify ALL joints in each action")
