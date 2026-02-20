#!/usr/bin/env python3
"""
6_calibrate_helper.py
Interactive calibration helper for SO-101 robot arms
"""

import subprocess
import sys
import glob


def find_ports():
    """Find available USB modem ports"""
    ports = glob.glob('/dev/tty.usbmodem*')
    return sorted(ports)


def print_header(text):
    """Print formatted header"""
    print("\n" + "=" * 60)
    print(text)
    print("=" * 60)


def print_section(text):
    """Print formatted section"""
    print("\n" + "-" * 60)
    print(text)
    print("-" * 60)


def confirm(prompt):
    """Ask for user confirmation"""
    response = input(f"{prompt} (y/n): ").strip().lower()
    return response == 'y' or response == 'yes'


def show_midpoint_guide():
    """Display visual guide for midpoint positioning"""
    print("\n📐 MIDPOINT POSITION GUIDE")
    print("=" * 60)
    print("""
Position your robot arm with:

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

CHECKLIST:
✓ Base facing forward (not rotated)
✓ Shoulder at ~90° (arm horizontal)
✓ Elbow bent at ~90° (right angle)
✓ Wrist straight (not rolled)
✓ Wrist at neutral ~90°
✓ Gripper half-open
""")


def run_calibration(arm_type, port, arm_id):
    """Run calibration command"""
    print(f"\n🚀 Starting calibration for {arm_type}...")
    print(f"Port: {port}")
    print(f"ID: {arm_id}")
    
    if arm_type == "follower":
        cmd = [
            "lerobot-calibrate",
            f"--robot.type=so101_follower",
            f"--robot.port={port}",
            f"--robot.id={arm_id}"
        ]
    else:  # leader
        cmd = [
            "lerobot-calibrate",
            f"--teleop.type=so101_leader",
            f"--teleop.port={port}",
            f"--teleop.id={arm_id}"
        ]
    
    print(f"\nCommand: {' '.join(cmd)}")
    print("\n" + "⚠️  CALIBRATION INSTRUCTIONS" + "\n")
    print("1. When prompted, press ENTER to confirm center position")
    print("2. Then manually move EACH joint through its full range:")
    print("   - Start at one extreme")
    print("   - Move through middle")
    print("   - End at other extreme")
    print("3. Move slowly and smoothly")
    print("4. Don't force joints beyond mechanical limits")
    print("\nPress Enter to start...")
    input()
    
    try:
        subprocess.run(cmd, check=True)
        print(f"\n✅ {arm_type.capitalize()} arm calibration complete!")
        return True
    except subprocess.CalledProcessError as e:
        print(f"\n❌ Calibration failed: {e}")
        return False
    except KeyboardInterrupt:
        print("\n\n⚠️  Calibration cancelled by user")
        return False


def main():
    print_header("SO-101 Robot Arm Calibration Helper")
    
    # Check for ports
    print("\n1️⃣  Checking for connected robots...")
    ports = find_ports()
    
    if not ports:
        print("❌ No USB modem devices found!")
        print("Please connect your robot(s) via USB and try again.")
        sys.exit(1)
    
    print(f"✅ Found {len(ports)} device(s):")
    for i, port in enumerate(ports, 1):
        print(f"   {i}. {port}")
    
    # Check conda environment
    print("\n2️⃣  Checking environment...")
    try:
        import lerobot
        print(f"✅ LeRobot {lerobot.__version__} is available")
    except ImportError:
        print("❌ LeRobot not found!")
        print("Make sure conda environment 'lerobot' is activated:")
        print("   conda activate lerobot")
        sys.exit(1)
    
    # Determine which arms to calibrate
    print_section("Which arms do you want to calibrate?")
    
    if len(ports) >= 2:
        print("\nYou have 2 devices connected.")
        print("1. Calibrate follower only")
        print("2. Calibrate leader only")
        print("3. Calibrate both (recommended)")
        choice = input("\nChoice (1/2/3): ").strip()
        
        calibrate_follower = choice in ['1', '3']
        calibrate_leader = choice in ['2', '3']
    else:
        print("\nYou have 1 device connected.")
        print("Which arm is it?")
        print("1. Follower arm (the robot)")
        print("2. Leader arm (the controller)")
        choice = input("\nChoice (1/2): ").strip()
        
        calibrate_follower = choice == '1'
        calibrate_leader = choice == '2'
    
    # Get port assignments
    print_section("Port Assignments")
    
    follower_port = None
    leader_port = None
    
    if calibrate_follower and calibrate_leader:
        print("\nAssign ports:")
        print("\nAvailable ports:")
        for i, port in enumerate(ports, 1):
            print(f"   {i}. {port}")
        
        follower_idx = int(input(f"\nFollower arm port (1-{len(ports)}): ").strip()) - 1
        follower_port = ports[follower_idx]
        
        remaining = [p for i, p in enumerate(ports) if i != follower_idx]
        if remaining:
            print(f"\nLeader arm port: {remaining[0]}")
            leader_port = remaining[0]
    elif calibrate_follower:
        follower_port = ports[0]
        print(f"\nFollower arm port: {follower_port}")
    elif calibrate_leader:
        leader_port = ports[0]
        print(f"\nLeader arm port: {leader_port}")
    
    # Show midpoint guide
    show_midpoint_guide()
    
    if not confirm("\nHave you positioned the arm(s) at midpoint?"):
        print("\n⚠️  Please position arm(s) at midpoint first!")
        print("See CALIBRATION_GUIDE.md for details.")
        sys.exit(0)
    
    # Calibrate follower
    if calibrate_follower:
        print_header("CALIBRATING FOLLOWER ARM")
        success = run_calibration("follower", follower_port, "my_follower_arm")
        if not success:
            sys.exit(1)
    
    # Calibrate leader
    if calibrate_leader:
        print_header("CALIBRATING LEADER ARM")
        success = run_calibration("leader", leader_port, "my_leader_arm")
        if not success:
            sys.exit(1)
    
    # Success!
    print_header("🎉 CALIBRATION COMPLETE!")
    
    print("\n✅ Your robot arm(s) are now calibrated!")
    print("\n📝 Calibration files saved to:")
    print("   ~/.cache/huggingface/lerobot/calibration/")
    
    print("\n🎯 Next Steps:")
    print("\n1. Test teleoperation:")
    if calibrate_follower and calibrate_leader:
        print(f"""
    python -m lerobot.teleoperate \\
        --robot.type=so101_follower \\
        --robot.port={follower_port} \\
        --robot.id=my_follower_arm \\
        --teleop.type=so101_leader \\
        --teleop.port={leader_port} \\
        --teleop.id=my_leader_arm
""")
    
    print("\n2. Try Chuck integration:")
    print("   See examples/README.md for details")
    
    print("\n3. Collect training data:")
    print("   See QUICKSTART.md for instructions")
    
    print("\n📚 For more information:")
    print("   - CALIBRATION_GUIDE.md - Complete guide")
    print("   - CALIBRATION_QUICK_REFERENCE.md - Quick reference")
    print("   - COMMANDS_CHEATSHEET.md - Command reference")


if __name__ == '__main__':
    try:
        main()
    except KeyboardInterrupt:
        print("\n\n⚠️  Interrupted by user")
        sys.exit(1)
