# Command Cheat Sheet

Quick reference for common commands.

## Environment

```bash
# Activate conda environment
conda activate lerobot

# Deactivate
conda deactivate

# List all conda environments
conda env list
```

## Robot Hardware

```bash
# Find connected USB devices
ls /dev/tty.usbmodem*

# Test robot connection
python examples/5_test_robot_connection.py

# Calibrate follower arm
lerobot-calibrate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[PORT] \
    --robot.id=my_follower_arm

# Calibrate leader arm
lerobot-calibrate \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[PORT] \
    --teleop.id=my_leader_arm

# Manual teleoperation (without cameras)
python -m lerobot.teleoperate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER] \
    --robot.id=my_follower_arm \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER] \
    --teleop.id=my_leader_arm

# Find cameras
lerobot-find-cameras opencv

# Teleoperation with cameras
python -m lerobot.teleoperate \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER] \
    --robot.id=my_follower_arm \
    --robot.cameras='{ fixed: {type: opencv, index_or_path: 0, width: 640, height: 480, fps: 30}, handeye: {type: opencv, index_or_path: 1, width: 640, height: 480, fps: 30}}' \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER] \
    --teleop.id=my_leader_arm \
    --display_data=true
```

## Chuck

```bash
# Run a Chuck script
chuck script.ck

# Check Chuck version
chuck --version

# Chuck with verbose output
chuck --verbose script.ck

# Remove a running shred
chuck --remove N

# Check Chuck status
chuck --status
```

## Integration (Chuck + Robot)

```bash
# Terminal 1: Python OSC receiver (mock mode)
cd /Users/yikaili/Downloads/chuck_lerobot/examples
conda activate lerobot
python 4_robot_osc_receiver.py --mock

# Terminal 2: Chuck OSC sender
cd /Users/yikaili/Downloads/chuck_lerobot/examples
chuck 3_chuck_osc_sender.ck

# Real robot mode (after calibration)
python 4_robot_osc_receiver.py \
    --robot-port /dev/tty.usbmodem[PORT]
```

## Examples

```bash
cd /Users/yikaili/Downloads/chuck_lerobot/examples

# Hello world
chuck 1_hello_chuck.ck

# Musical scale
chuck 2_musical_scale.ck

# OSC sender
chuck 3_chuck_osc_sender.ck

# OSC receiver (Python)
python 4_robot_osc_receiver.py --mock

# System test
python 5_test_robot_connection.py
```

## Data Collection

```bash
# Record demonstrations
python -m lerobot.record \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER] \
    --robot.id=my_follower_arm \
    --robot.cameras='{ handeye: {type: opencv, index_or_path: 0, width: 640, height: 480, fps: 30}, front: {type: opencv, index_or_path: 1, width: 640, height: 480, fps: 30}}' \
    --teleop.type=so101_leader \
    --teleop.port=/dev/tty.usbmodem[LEADER] \
    --teleop.id=my_leader_arm \
    --display_data=true \
    --dataset.repo_id=YOUR_USERNAME/demo \
    --dataset.num_episodes=20 \
    --dataset.single_task="Task description"
```

## Training

```bash
# Train a policy
python src/lerobot/scripts/train.py \
    --dataset.repo_id=YOUR_USERNAME/demo \
    --policy.type=act \
    --output_dir=outputs/train/act_test \
    --job_name=act_test \
    --policy.device=cuda \
    --wandb.enable=false \
    --policy.push_to_hub=false
```

## Inference

```bash
# Run trained model
python -m lerobot.record \
    --robot.type=so101_follower \
    --robot.port=/dev/tty.usbmodem[FOLLOWER] \
    --robot.id=my_follower_arm \
    --robot.cameras='{ handeye: {type: opencv, index_or_path: 0, width: 640, height: 480, fps: 30}, front: {type: opencv, index_or_path: 1, width: 640, height: 480, fps: 30}}' \
    --display_data=true \
    --dataset.repo_id=YOUR_USERNAME/eval_so101 \
    --dataset.single_task="Task description" \
    --policy.path=outputs/train/act_test/checkpoints/100000/pretrained_model
```

## Troubleshooting

```bash
# Check if port is in use
lsof -i :5000

# Kill process on port
kill -9 $(lsof -t -i:5000)

# Check USB devices
system_profiler SPUSBDataType

# View conda packages
conda list

# Update a package
conda install -n lerobot PACKAGE=VERSION

# Python package info
pip show PACKAGE

# Check Python path
python -c "import sys; print('\n'.join(sys.path))"
```

## File Locations

```bash
# Project directory
cd /Users/yikaili/Downloads/chuck_lerobot

# Examples
cd /Users/yikaili/Downloads/chuck_lerobot/examples

# LeRobot source
cd /Users/yikaili/Downloads/chuck_lerobot/lerobot

# Conda environment
/opt/homebrew/Caskroom/miniforge/base/envs/lerobot

# Chuck binary
/usr/local/bin/chuck
```

## Emergency Stop

```bash
# Stop any running command
Ctrl+C

# Kill all Chuck processes
pkill chuck

# Kill all Python processes (careful!)
pkill python
```

## Quick Tests

```bash
# Test 1: Chuck works
chuck --version

# Test 2: Conda env works
conda activate lerobot && python --version

# Test 3: Robot detected
ls /dev/tty.usbmodem*

# Test 4: LeRobot installed
python -c "import lerobot; print(lerobot.__version__)"

# Test 5: OSC library
python -c "import pythonosc; print('OSC OK')"

# Test 6: Chuck + sound
chuck examples/1_hello_chuck.ck
```

## Useful Shortcuts

```bash
# Activate and go to examples
alias lerobot-ex='conda activate lerobot && cd /Users/yikaili/Downloads/chuck_lerobot/examples'

# Quick test
alias lerobot-test='conda activate lerobot && python /Users/yikaili/Downloads/chuck_lerobot/examples/5_test_robot_connection.py'

# Add to ~/.zshrc to make permanent:
echo "alias lerobot-ex='conda activate lerobot && cd /Users/yikaili/Downloads/chuck_lerobot/examples'" >> ~/.zshrc
echo "alias lerobot-test='conda activate lerobot && python /Users/yikaili/Downloads/chuck_lerobot/examples/5_test_robot_connection.py'" >> ~/.zshrc
source ~/.zshrc
```
