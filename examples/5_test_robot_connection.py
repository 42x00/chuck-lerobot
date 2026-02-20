#!/usr/bin/env python3
"""
5_test_robot_connection.py
Test script to find and verify robot connection
"""

import sys
import glob

def find_usb_ports():
    """Find all USB modem devices on macOS"""
    ports = glob.glob('/dev/tty.usbmodem*')
    return ports


def main():
    print("=" * 60)
    print("SO-101 Robot Connection Test")
    print("=" * 60)
    
    # Find USB ports
    print("\n1. Searching for USB devices...")
    ports = find_usb_ports()
    
    if not ports:
        print("   ❌ No USB modem devices found!")
        print("   Make sure your robot is connected via USB.")
        return 1
    
    print(f"   ✅ Found {len(ports)} device(s):")
    for port in ports:
        print(f"      - {port}")
    
    # Check conda environment
    print("\n2. Checking Python environment...")
    try:
        import lerobot
        print(f"   ✅ LeRobot installed: {lerobot.__version__}")
    except ImportError:
        print("   ❌ LeRobot not found!")
        print("   Activate conda environment: conda activate lerobot")
        return 1
    
    # Check for feetech support
    print("\n3. Checking Feetech motor support...")
    try:
        # Try importing from lerobot's vendored version
        from lerobot.common.robot_devices.motors.feetech import FeetechMotorsBus
        print("   ✅ Feetech motors support available")
    except ImportError as e:
        print("   ⚠️  Feetech support may have issues")
        print(f"   Error: {e}")
    
    # Check Chuck installation
    print("\n4. Checking Chuck installation...")
    import subprocess
    try:
        result = subprocess.run(['chuck', '--version'], 
                              capture_output=True, text=True)
        if result.returncode == 0:
            version = result.stdout.strip() or result.stderr.strip()
            print(f"   ✅ ChucK installed: {version}")
        else:
            print("   ❌ ChucK not working properly")
            return 1
    except FileNotFoundError:
        print("   ❌ ChucK not found!")
        print("   Install with: brew install chuck")
        return 1
    
    # Check OSC library
    print("\n5. Checking OSC support...")
    try:
        import pythonosc
        print("   ✅ python-osc installed")
    except ImportError:
        print("   ⚠️  python-osc not found (needed for ChucK integration)")
        print("   Install with: pip install python-osc")
    
    print("\n" + "=" * 60)
    print("✅ System check complete!")
    print("=" * 60)
    
    print("\nNext steps:")
    print("1. Calibrate your robot arms:")
    print(f"   lerobot-calibrate --robot.type=so101_follower \\")
    print(f"       --robot.port={ports[0]} \\")
    print(f"       --robot.id=my_follower_arm")
    print()
    print("2. Test teleoperation (once you have both arms connected)")
    print("3. Try ChucK examples in the examples/ folder")
    
    return 0


if __name__ == '__main__':
    sys.exit(main())
