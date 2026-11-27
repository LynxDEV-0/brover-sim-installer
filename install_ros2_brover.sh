#!/bin/bash

set -e

echo "|--- STEP 1: Including repositories..."
sudo apt-get update
sudo apt-get install software-properties-common -y
sudo add-apt-repository universe -y

echo "|--- STEP 2: Installing keys and ROS2 repositories..."
sudo apt-get update && sudo apt-get install curl -y
sudo apt-get update && sudo apt-get install curl git -y
export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F\" '{print $4}')
curl -L -o /tmp/ros2-apt-source.deb https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb
sudo dpkg -i /tmp/ros2-apt-source.deb

echo "|--- STEP 3: Installing dev-tools..."
sudo apt-get update -y && sudo apt-get install ros-dev-tools -y

echo "|--- STEP 4: System update and ROS 2 Jazzy installation..."
sudo apt-get update -y
sudo apt-get upgrade -y
sudo apt-get install ros-jazzy-desktop -y

echo "|--- STEP 5: Rosdep initialization..."
if [ ! -f /etc/ros/rosdep/sources.list.d/20-default.list ]; then
    sudo rosdep init
fi
rosdep update

echo "|--- STEP 6: Colcon workspace setup..."
sudo apt-get install python3-colcon-common-extensions -y
mkdir -p ~/ros2_ws/src
cd ~/ros2_ws
colcon build --symlink-install

if ! grep -q "source /opt/ros/jazzy/setup.bash" ~/.bashrc; then
    echo "source /opt/ros/jazzy/setup.bash" >> ~/.bashrc
fi
if ! grep -q "source ~/ros2_ws/install/setup.bash" ~/.bashrc; then
    echo "source ~/ros2_ws/install/setup.bash" >> ~/.bashrc
fi

source /opt/ros/jazzy/setup.bash
source ~/ros2_ws/install/setup.bash

echo "|--- STEP 7: Gazebo Harminic installation..."
sudo apt-get install ros-jazzy-ros-gz -y

echo "|--- STEP 8: Installing Brover-5E simulation pocket..."
sudo apt-get install python3-colcon-common-extensions ros-jazzy-ros-gz ros-jazzy-robot-state-publisher ros-jazzy-rviz2 ros-jazzy-joint-state-publisher ros-jazzy-xacro ros-jazzy-rclpy -y

cd ~/ros2_ws/src
if [ ! -d "brover_simulation" ]; then
    git clone https://github.com/NikolayIvanovWS/brover_simulation.git
else
    echo "WARN: brover_simulation already exists!"
fi

cd ~/ros2_ws
colcon build

echo "|--- STEP 9: Installing tf-transformations..."
sudo apt install ros-${ROS_DISTRO}-tf-transformations

echo "|--- THE END: Installation succeded!"
echo "RESTART TO APPLY CHANGES!"
