# Design and Simulation of a Switching Controller for Adaptive and Standard Cruise Control

*Note: This project serves as a foundational exploration of model-based design, demonstrating the end-to-end development of vehicle longitudinal control systems and the translation of physical kinematic constraints into optimized digital logic.*

##  Project Overview
This project focuses on the modeling and control of vehicle longitudinal dynamics. It involves the development of two distinct control systems—a Standard Cruise Control (CC) and an Adaptive Cruise Control (ACC)—and the design of a robust, hardware-optimized switching logic to manage the transition between them safely. 

The entire system was modeled, simulated, and validated using **MATLAB/Simulink**.

---

##  1. Vehicle Longitudinal Dynamics Modeling
Before implementing the controllers, the physical dynamics of the vehicle were mathematically modeled to ensure realistic simulation. The plant model accounts for the primary forces acting on the vehicle in the longitudinal direction, including:
* **Tractive/Braking Force:** The control input from the powertrain and braking system.
* **Aerodynamic Drag:** Modeled as a function of the vehicle's squared velocity.
* **Rolling Resistance & Incline:** Accounting for friction and road gradients.

This dynamic plant model serves as the foundation for tuning and testing the subsequent control algorithms.

---

##  2. Controller Design

### Cruise Control (CC)
The standard CC system was designed to maintain a driver-set target velocity. The controller computes the necessary control effort (acceleration/braking) to minimize the error between the vehicle's current speed and the reference speed, ensuring smooth and passenger-comfortable velocity tracking in the absence of leading traffic.

### Adaptive Cruise Control (ACC)
The ACC system steps in when a leading vehicle is detected. Instead of tracking a fixed speed, the ACC regulates the vehicle's speed to maintain a dynamic safe following distance ($d\_safe$). The controller continuously processes the relative distance ($d\_rel$) and the relative velocity between the ego vehicle and the leader to ensure collision avoidance while maintaining traffic flow.

---

##  3. Digital Switching Logic & Hardware Translation
To manage the transition between CC and ACC, a model-based switching system was developed. Rather than relying on complex software branching, the zone constraints were translated directly into combinational digital logic—highly optimized for downstream HDL synthesis (e.g., FPGA deployment).

### Defining the Physical Zones
* **Zone 1 (Z1 - Danger Zone):** $d\_rel < d\_safe$. System must switch to ACC.
* **Zone 2 (Z2 - Buffer Zone):** $d\_safe \le d\_rel \le d\_safe + m$. A hysteresis buffer to prevent high-frequency switching oscillation.
* **Zone 3 (Z3 - Safe Zone):** $d\_rel > d\_safe + m$. Path is clear, default to CC.

### Boolean Variables & Truth Table
* **A:** $d\_rel < d\_safe$ (1 if true, 0 if false)
* **B:** $d\_rel > d\_safe + m$ (1 if true, 0 if false)
* **D:** Current Controller State (0 = CC active, 1 = ACC active)
* **y:** Output Switching Signal (0 = Switch to CC, 1 = Switch to ACC)

| A ($d\_rel < d\_safe$) | B ($d\_rel > d\_safe+m$) | D (Current State) | y (Output State) | Active Zone |
|:---:|:---:|:---:|:---:|:---:|
| 0 | 0 | 0 | **0** | Z2 (Buffer - hold CC) |
| 0 | 0 | 1 | **1** | Z2 (Buffer - hold ACC)|
| 0 | 1 | 0 | **0** | Z3 (Safe - CC) |
| 0 | 1 | 1 | **0** | Z3 (Safe - CC) |
| 1 | 0 | 0 | **1** | Z1 (Danger - ACC) |
| 1 | 0 | 1 | **1** | Z1 (Danger - ACC) |
| 1 | 1 | 0 | **X** | Impossible State |
| 1 | 1 | 1 | **X** | Impossible State |

### Boolean Minimization
Extracting the Sum of Products (SOP) yields:  
$$y = \overline{A}\overline{B}D + A\overline{B}\overline{D} + A\overline{B}D$$

Minimizing for hardware efficiency:
1. Factor out $A\overline{B}$: $y = \overline{A}\overline{B}D + A\overline{B}(\overline{D} + D)$
2. Apply identity $(\overline{D} + D = 1)$: $y = \overline{A}\overline{B}D + A\overline{B}$
3. Factor out $\overline{B}$: $y = \overline{B}(\overline{A}D + A)$
4. Apply absorption $(\overline{A}D + A = D + A)$: **$y = \overline{B}(D + A)$**

### Final Implementation Model
The minimized logic, **$y = \overline{B}(D + A)$**, controls the final output multiplexer of the system, mathematically represented as:
$$U = y \cdot ACC + (1 - y) \cdot CC$$

This combinational logic efficiently drives a 2-to-1 multiplexer, selecting between the computed ACC and CC control efforts with minimal computational overhead.

---

##  Tools & Technologies
* **MATLAB / Simulink:** Dynamic system modeling, control theory implementation, and real-time driving scenario simulation.
* **Control Systems:** PID control, kinematic modeling, longitudinal vehicle dynamics.
* **Digital Logic Design:** Truth tables, Boolean minimization, and multiplexer-based hardware abstraction for switching systems.
