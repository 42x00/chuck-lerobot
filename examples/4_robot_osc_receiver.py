#!/usr/bin/env python3
"""
4_robot_osc_receiver.py
Python script to receive OSC messages from ChucK and control the robot
"""

import argparse
from pythonosc import dispatcher, osc_server
import time

# Mock robot class for testing without hardware
class MockRobot:
    def __init__(self, port):
        self.port = port
        self.joint_positions = [0.0] * 6
        print(f"Mock Robot initialized on {port}")
        print("(This is a simulation - no actual robot connected)")
    
    def set_joint_position(self, joint_id, position):
        if 0 <= joint_id < 6:
            self.joint_positions[joint_id] = position
            return True
        return False
    
    def get_joint_positions(self):
        return self.joint_positions


def handle_joint_command(address, *args):
    """Handle incoming OSC messages for joint control"""
    joint_id = args[0]
    position = args[1]
    
    # Clamp position to valid range
    position = max(0.0, min(1.0, position))
    
    # Update robot (using mock for now)
    robot.set_joint_position(joint_id, position)
    
    print(f"Joint {joint_id} -> {position:.3f}")


def main():
    parser = argparse.ArgumentParser(description='OSC Robot Controller')
    parser.add_argument('--ip', default='127.0.0.1', help='IP address to listen on')
    parser.add_argument('--port', type=int, default=5000, help='Port to listen on')
    parser.add_argument('--robot-port', default='/dev/tty.usbmodem5A680101711', 
                        help='Robot serial port')
    parser.add_argument('--mock', action='store_true', 
                        help='Use mock robot (no hardware required)')
    
    args = parser.parse_args()
    
    # Initialize robot
    global robot
    
    if args.mock:
        robot = MockRobot(args.robot_port)
    else:
        # TODO: Initialize real robot when ready
        # from lerobot.common.robot_devices.robots.so101 import So101Robot
        # robot = So101Robot(robot_type="so101_follower", port=args.robot_port)
        print("Real robot support coming soon - using mock for now")
        robot = MockRobot(args.robot_port)
    
    # Setup OSC server
    disp = dispatcher.Dispatcher()
    disp.map("/robot/joint", handle_joint_command)
    
    server = osc_server.ThreadingOSCUDPServer(
        (args.ip, args.port), disp)
    
    print(f"\nOSC Robot Controller")
    print(f"Listening on {args.ip}:{args.port}")
    print(f"Robot port: {args.robot_port}")
    print("\nWaiting for OSC messages from ChucK...")
    print("Press Ctrl+C to stop\n")
    
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\n\nShutting down...")
        server.shutdown()


if __name__ == '__main__':
    main()
