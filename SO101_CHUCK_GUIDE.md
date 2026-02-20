# SO-101 Robot Arm with Chuck - Complete Guide

## Overview

This guide covers:
1. Setting up the SO-101 robot arm with LeRobot on macOS
2. Learning Chuck music programming language
3. Integrating Chuck to control the robot arm movements

## Part 1: SO-101 Robot Arm Setup on macOS

### 1.1 Install Miniconda

Download and install Miniconda for macOS:
```bash
# Download Miniconda
curl -O https://repo.anaconda.com/miniconda/Miniconda3-latest-MacOSX-x86_64.sh

# Install Miniconda
bash Miniconda3-latest-MacOSX-x86_64.sh
```

Follow the prompts and restart your terminal after installation.

### 1.2 Create LeRobot Virtual Environment

```bash
# Create virtual environment with Python 3.10 and ffmpeg
conda create -n lerobot python=3.10 ffmpeg=7.1.1 -c conda-forge

# Activate the environment
conda activate lerobot
```

### 1.3 Clone and Install LeRobot

```bash
# Clone the LeRobot repository
git clone https://github.com/huggingface/lerobot.git
cd lerobot

# Install LeRobot with Feetech motor support (SO-101 uses Feetech motors)
pip install -e ".[feetech]"
```

### 1.4 Find USB Ports

On macOS, the robot arm will appear as `/dev/tty.usbmodem*`:

```bash
# Find available ports
lerobot-find-port
```

You should see two ports:
- One for the **leader arm** (the one you control)
- One for the **follower arm** (the one that mimics)

### 1.5 Setup Motors (if needed)

If you built the robot from scratch, set up motor IDs:

```bash
# For follower arm
lerobot-setup-motors \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[YOUR_PORT]

# For leader arm
lerobot-setup-motors \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[YOUR_PORT]
```

### 1.6 Calibrate the Robot Arms

Calibration ensures both arms have matching position values:

```bash
# Calibrate follower arm
lerobot-calibrate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER_PORT] \
    --robot.id=my_follower_arm

# Calibrate leader arm
lerobot-calibrate \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER_PORT] \
    --teleop.id=my_leader_arm
```

### 1.7 Test Teleoperation

Test basic control without cameras:

```bash
python -m lerobot.teleoperate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER_PORT] \
    --robot.id=my_follower_arm \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER_PORT] \
    --teleop.id=my_leader_arm
```

## Part 2: Chuck Programming Language Basics

### 2.1 What is Chuck?

Chuck is a **strongly-timed, concurrent** programming language for real-time sound synthesis and music creation. Key features:
- Precise timing control
- Real-time audio processing
- Concurrent/parallel programming model
- Support for MIDI, HID devices, and more

### 2.2 Install Chuck on macOS

```bash
# Using Homebrew
brew install chuck

# Or download from https://chuck.cs.princeton.edu/
```

### 2.3 Chuck Basics

#### Hello World in Chuck
```chuck
// hello_world.ck
// Print to console
<<< "Hello World!" >>>;

// Make a sound
SinOsc s => dac;
440 => s.freq;
0.5 => s.gain;

// Advance time (let it play for 2 seconds)
2::second => now;
```

Run it:
```bash
chuck hello_world.ck
```

#### Chuck Time System
Chuck's unique time-based programming:

```chuck
// Time durations
1::second => now;        // Wait 1 second
500::ms => now;          // Wait 500 milliseconds
1::minute => now;        // Wait 1 minute

// Get current time
now => time t;
```

#### Chuck Syntax Basics

```chuck
// Variables
int myInt;
float myFloat;
3.14 => myFloat;         // ChucK operator (assignment)

// Arrays
int numbers[10];
5 => numbers[0];

// Functions
fun void myFunction(int x) {
    <<< "Value:", x >>>;
}

// Loops
for (0 => int i; i < 10; i++) {
    <<< i >>>;
}

// Oscillators and Audio
SinOsc osc => dac;       // Sine wave to speaker
440 => osc.freq;         // Set frequency
0.5 => osc.gain;         // Set volume
```

#### Musical Example
```chuck
// musical_scale.ck
// Play a C major scale

[60, 62, 64, 65, 67, 69, 71, 72] @=> int scale[];  // MIDI note numbers

SinOsc s => dac;
0.5 => s.gain;

for (0 => int i; i < scale.size(); i++) {
    Std.mtof(scale[i]) => s.freq;  // MIDI to frequency
    200::ms => now;
}
```

### 2.4 Chuck Resources

- **Documentation**: https://chuck.cs.princeton.edu/doc/
- **API Reference**: https://chuck.cs.princeton.edu/doc/reference/
- **Examples**: https://chuck.cs.princeton.edu/doc/examples/
- **Tutorial**: https://chuck.stanford.edu/doc/learn/tutorial.html
- **Online IDE**: https://chuck.cs.princeton.edu/webchuck/ide/

## Part 3: Integrating Chuck with SO-101 Robot

### 3.1 Concept

The integration involves:
1. **Chuck** - Generates control signals based on music/sound/time
2. **Python Bridge** - Converts Chuck output to robot commands
3. **LeRobot** - Controls the physical robot arm

### 3.2 Approach 1: OSC (Open Sound Control)

Chuck supports OSC for inter-process communication:

#### Chuck side (send OSC messages)
```chuck
// chuck_robot_osc.ck
// Send OSC messages to control robot

// Setup OSC
OscOut xmit;
xmit.dest("localhost", 5000);

// Function to send joint position
fun void moveJoint(int joint, float position) {
    xmit.start("/robot/joint");
    joint => xmit.add;
    position => xmit.add;
    xmit.send();
}

// Create musical pattern that controls robot
SinOsc osc => dac;

while (true) {
    // Map sound frequency to robot position
    Math.sin(now/second) => float wave;
    
    // Map wave (-1 to 1) to joint position (0 to 1)
    (wave + 1) / 2 => float position;
    
    // Send to robot joint 1
    moveJoint(1, position);
    
    // Also make sound
    440 + (wave * 100) => osc.freq;
    
    50::ms => now;
}
```

#### Python side (receive OSC and control robot)
```python
# robot_osc_receiver.py
from pythonosc import dispatcher, osc_server
from lerobot.common.robot_devices.robots.so101 import So101Robot
import threading

# Initialize robot
robot = So101Robot(
    robot_type="so101_follower",
    port="/dev/tty.usbmodem[YOUR_PORT]"
)

def handle_joint_command(address, *args):
    joint_id = args[0]
    position = args[1]
    
    # Map position to robot's coordinate system
    # Update robot joint position
    robot.set_joint_position(joint_id, position)
    print(f"Moving joint {joint_id} to {position}")

# Setup OSC server
disp = dispatcher.Dispatcher()
disp.map("/robot/joint", handle_joint_command)

server = osc_server.ThreadingOSCUDPServer(
    ("127.0.0.1", 5000), disp)

print("Starting OSC server on port 5000...")
server.serve_forever()
```

### 3.3 Approach 2: File-based Communication

Simpler approach using shared files:

#### Chuck writes commands to file
```chuck
// chuck_robot_file.ck
FileIO fout;
fout.open("robot_commands.txt", FileIO.WRITE);

while (true) {
    // Generate control signal
    Math.sin(now/second) => float wave;
    (wave + 1) / 2 => float position;
    
    // Write to file
    fout <= position <= " " <= now/second <= "\n";
    
    100::ms => now;
}
```

#### Python reads and controls robot
```python
# robot_file_reader.py
import time
from lerobot.common.robot_devices.robots.so101 import So101Robot

robot = So101Robot(...)

with open('robot_commands.txt', 'r') as f:
    for line in f:
        position, timestamp = line.strip().split()
        robot.set_joint_position(1, float(position))
        time.sleep(0.1)
```

### 3.4 Example Use Cases

1. **Musical Robot Dance**
   - Chuck generates rhythmic patterns
   - Robot arm moves in sync with music
   - Each joint controlled by different musical element

2. **Sonification of Robot Movement**
   - Robot performs tasks
   - Chuck generates sounds based on robot state
   - Audio feedback for robot actions

3. **Interactive Performance**
   - Microphone input to Chuck
   - Audio analysis controls robot movements
   - Real-time audio-visual performance

## Part 4: Next Steps

1. **Setup Environment**
   - Install Miniconda and create lerobot environment
   - Install and test Chuck

2. **Test Robot Arm**
   - Connect and calibrate both arms
   - Test teleoperation

3. **Simple Integration**
   - Start with file-based communication
   - Write simple Chuck program to generate positions
   - Python script to read and control robot

4. **Advanced Integration**
   - Implement OSC communication
   - Real-time audio-to-motion mapping
   - Create interactive performances

## Resources

### SO-101 Robot
- Hiwonder Documentation: https://docs.hiwonder.com/projects/LeRobot/en/latest/
- LeRobot GitHub: https://github.com/huggingface/lerobot
- HuggingFace Docs: https://huggingface.co/docs/lerobot

### Chuck Programming
- Official Site: https://chuck.cs.princeton.edu/
- Documentation: https://chuck.cs.princeton.edu/doc/
- WebChucK IDE: https://chuck.cs.princeton.edu/webchuck/ide/
- Discord: https://discord.gg/chuck

### Integration Libraries
- python-osc: `pip install python-osc`
- PyTorch (for LeRobot): Already included in lerobot installation
