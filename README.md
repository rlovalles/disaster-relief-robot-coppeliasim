# Disaster-Relief Search Robot — CoppeliaSim

A search-and-rescue robot prototype built in [CoppeliaSim](https://www.coppeliarobotics.com/), simulating an autonomous robot tasked with navigating a debris-filled wildfire evacuation zone to locate a survivor.

## Overview

The scenario: after a wildfire threatens a neighborhood, first responders need to confirm no one has been left behind before crews move in or the area becomes unsafe. This project simulates a robot that autonomously searches a cluttered environment and identifies a specific target object representing a survivor, while navigating around obstacles it encounters along the way.

The robot is built on top of CoppeliaSim's BubbleRob tutorial platform, extended with a custom two-sensor architecture and reactive control logic written in Lua.

## Environment

- A debris pile (two cylinder obstacles) simulating fallen branches or damaged structures
- A barricade of cube and cylinder obstacles surrounding the survivor's location, simulating a cluttered, hard-to-navigate disaster zone
- A distinct target object (`Cylinder_To_Detect`) representing the survivor

## Architecture

The robot uses **two proximity sensors**, each with a distinct purpose:

| Sensor | Purpose |
|---|---|
| `sensingNose_To_Detect` | Identifies the survivor object specifically. When it detects an object aliased `Cylinder_To_Detect`, the robot logs a detection event and updates a counter, distinguishing a successful find from a generic obstacle encounter. |
| `sensingNoseBack` | Detects obstacles behind the robot during reverse maneuvers, preventing it from backing blindly into debris it can't see and allowing more efficient navigation through the cluttered environment. |

The robot's original front-facing sensor (from the base BubbleRob tutorial) continues to handle general forward obstacle avoidance, triggering a reactive backup-and-turn behavior whenever it detects something in the robot's path.

## How It Works

1. The robot moves forward until its front sensor detects an obstacle.
2. On detection, it reverses and turns for a set duration to clear the obstacle.
3. While reversing, its rear sensor checks for obstacles behind it — if something is detected close in, the reverse maneuver is cut short to avoid a second collision.
4. Independently, the detection sensor continuously scans for the target survivor object. When found, it logs a detection message to the console and updates its counter.

## Files

- `bubbleRob_script.lua` — The full modified control script, including the added sensor initialization and detection/avoidance logic (built on top of CoppeliaSim's BubbleRob tutorial base script). Includes `sysCall_init` (sensor setup), `sysCall_sensing` (clearance tracking/graphing), `sysCall_actuation` (movement, detection, and avoidance logic), and `sysCall_cleanup` (UI teardown).

## Tools

- [CoppeliaSim Edu](https://www.coppeliarobotics.com/) — robotics simulation environment
- Lua — robot control scripting
