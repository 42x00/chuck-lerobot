#!/usr/bin/env python3
"""
7_robot_controller.py
Real robot controller - receives OSC from Chuck and controls SO-101
"""

import argparse
import time
import numpy as np
from pythonosc import dispatcher, osc_server
from threading import Thread, Lock

# Import LeRobot
from lerobot.robots.so_follower import SO101Follower, SO101FollowerConfig


class RobotController:
    def __init__(self, port, robot_id):
        """Initialize robot controller"""
        print(f"🤖 Initializing robot...")
        print(f"   Port: {port}")
        print(f"   ID: {robot_id}")
        
        # Create robot configuration
        config = SO101FollowerConfig(
            port=port,
            id=robot_id
        )
        
        # Create robot
        self.robot = SO101Follower(config)
        
        # Connect
        self.robot.connect()
        print(f"✅ Robot connected!")
        
        # Get current state
        observation = self.robot.get_observation()
        print(f"📊 Robot observation keys: {list(observation.keys())}")
        
        # Joint limits from calibration
        self.num_joints = 5  # shoulder_pan, shoulder_lift, elbow_flex, wrist_flex, gripper
        self.joint_names = ["shoulder_pan", "shoulder_lift", "elbow_flex", "wrist_flex", "gripper"]
        
        # Lock for thread safety
        self.lock = Lock()
        
        # Target positions in DEGREES (gripper uses 0-100)
        # Start at center: 0° for joints, 50 for gripper
        self.target_positions = [0.0, 0.0, 0.0, 0.0, 50.0]
        
        # Control loop running flag
        self.running = True
        
    def set_joint_position(self, joint_id, value):
        """Set target position for a joint
        
        Args:
            joint_id: 0-4 (shoulder_pan, shoulder_lift, elbow_flex, wrist_flex, gripper)
            value: Position in degrees (-90 to +90) or gripper (0-100)
        """
        with self.lock:
            if 0 <= joint_id < self.num_joints:
                # Clamp to safe ranges
                if joint_id == 4:  # gripper uses 0-100
                    value = max(0.0, min(100.0, value))
                else:  # other joints use degrees
                    value = max(-90.0, min(90.0, value))
                
                self.target_positions[joint_id] = value
                return True
        return False
    
    def update_robot(self):
        """Update robot with target positions"""
        with self.lock:
            # Create action dictionary with joint names
            action = {
                f"{joint}.pos": pos 
                for joint, pos in zip(self.joint_names, self.target_positions)
            }
            
            # Send to robot
            self.robot.send_action(action)
            
            return self.target_positions.copy()
    
    def control_loop(self, update_rate=20):
        """Main control loop - runs in background thread"""
        print(f"🔄 Starting control loop at {update_rate}Hz...")
        
        while self.running:
            try:
                positions = self.update_robot()
                time.sleep(1.0 / update_rate)
            except Exception as e:
                print(f"❌ Error in control loop: {e}")
                time.sleep(0.1)
    
    def move_to_stable_position(self):
        """Move to stable position before disconnect"""
        print("🛡️  Moving to stable rest position...")
        # Stable position in degrees: shoulder down, elbow bent
        stable_pos = [0.0, -20.0, 45.0, 0.0, 50.0]
        with self.lock:
            self.target_positions = stable_pos
        time.sleep(2)
        print("✅ Stable position reached")
    
    def disconnect(self):
        """Disconnect from robot"""
        self.running = False
        time.sleep(0.2)
        
        print("\n⚠️  Hold the robot arm to prevent falling!")
        print("Press Enter when ready to disconnect...")
        input()
        
        self.robot.disconnect()
        print("🔌 Robot disconnected")


def main():
    parser = argparse.ArgumentParser(description='OSC Robot Controller for SO-101')
    parser.add_argument('--ip', default='127.0.0.1', help='IP to listen on')
    parser.add_argument('--port', type=int, default=5000, help='OSC port to listen on')
    parser.add_argument('--robot-port', required=True, help='Robot serial port')
    parser.add_argument('--robot-id', default='my_follower_arm', help='Robot ID from calibration')
    parser.add_argument('--update-rate', type=int, default=20, help='Control loop Hz')
    
    args = parser.parse_args()
    
    print("=" * 60)
    print("🎵 ChucK → Robot Controller")
    print("=" * 60)
    
    # Initialize robot
    controller = RobotController(args.robot_port, args.robot_id)
    
    # Start control loop in background thread
    control_thread = Thread(target=controller.control_loop, args=(args.update_rate,))
    control_thread.daemon = True
    control_thread.start()
    
    # OSC message handlers
    def handle_joint(address, joint_id, position):
        """Handle single joint position command
        
        Args:
            joint_id: 0-4
            position: degrees for joints 0-3, 0-100 for gripper (joint 4)
        """
        controller.set_joint_position(joint_id, position)
        unit = "%" if joint_id == 4 else "°"
        print(f"Joint {joint_id} ({controller.joint_names[joint_id]}) → {position:.1f}{unit}")
    
    def handle_all_joints(address, *positions):
        """Handle all joints at once (degrees + gripper 0-100)"""
        for i, pos in enumerate(positions[:controller.num_joints]):
            controller.set_joint_position(i, pos)
        print(f"All joints → {[f'{p:.1f}' for p in positions[:controller.num_joints]]}")
    
    def handle_wave(address, amplitude, frequency):
        """Handle wave motion command (deprecated - use direct joint control)"""
        t = time.time()
        wave = amplitude * np.sin(2 * np.pi * frequency * t)
        controller.set_joint_position(0, wave)
    
    # Setup OSC server
    disp = dispatcher.Dispatcher()
    disp.map("/robot/joint", handle_joint)
    disp.map("/robot/all", handle_all_joints)
    disp.map("/robot/wave", handle_wave)
    
    server = osc_server.ThreadingOSCUDPServer(
        (args.ip, args.port), disp)
    
    print(f"\n🎧 OSC Server listening on {args.ip}:{args.port}")
    print(f"🤖 Robot ID: {args.robot_id}")
    print(f"⚡ Update rate: {args.update_rate}Hz")
    print("\n📡 Waiting for OSC messages from ChucK...")
    print("   /robot/joint <joint_id:int> <degrees:float>")
    print("   /robot/all <pan°> <lift°> <elbow°> <wrist°> <gripper%>")
    print("\n📏 Position format:")
    print("   Joints 0-3: DEGREES (-90° to +90°)")
    print("   Joint 4 (gripper): PERCENTAGE (0-100)")
    print("\n⚠️  Press Ctrl+C to stop\n")
    
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\n\n🛑 Stopping...")
    finally:
        server.shutdown()
        controller.move_to_stable_position()
        controller.disconnect()
        print("✅ Cleanup complete")


if __name__ == '__main__':
    main()
