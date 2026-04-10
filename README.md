# ACCtoCCsim
# Adaptive and Standard Cruise Control (ACC/CC) Switching Controller

## Overview
This project focuses on the design and simulation of a switching control system for autonomous longitudinal vehicle dynamics. It implements both Standard Cruise Control (CC) and Adaptive Cruise Control (ACC), featuring a robust transition logic between the two modes to ensure safety and passenger comfort.

## Core Features
* **Standard Cruise Control (CC):** Utilizes a Proportional controller to maintain a constant set speed regardless of surroundings.
* **Adaptive Cruise Control (ACC):** Utilizes parallel Proportional controllers to maintain a safe following distance and minimize relative velocity with a leading vehicle.
* **Hysteresis Switching Logic:** Implements a custom 3-zone Boolean switching logic (Safe Zone, ACC Zone, and a "do-nothing" Buffer Zone) to prevent frequent control oscillations during edge-case transitions.
* **Sensor Filtering:** Integrates a Hampel filter to process noisy radar sensor data (relative velocity and distance) and remove false detections and outliers.
* **Dynamic Constraints:** Includes acceleration and deceleration saturation limits to respect physical vehicle bounds and resistance forces.

## Tech Stack
* MATLAB / Simulink
* Vehicle Dynamics Modeling
* Control Systems Engineering (PID)

## Validation
The system was fully simulated and validated against dynamic driving scenarios featuring multiple actor vehicles. The ego vehicle successfully navigated multiple phases of leader-vehicle acceleration, constant speed, and deceleration while seamlessly switching between CC and ACC modes.
