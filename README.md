# Design and Simulation of a Switching Controller for Adaptive and Standard Cruise Control

*Note: This project serves as a foundational exploration of model-based design, demonstrating the translation of physical kinematic constraints into optimized digital logic for control systems.*

## 📌 Project Overview
This project models the longitudinal dynamics of a vehicle and develops a robust switching system between a Standard Cruise Control (CC) and an Adaptive Cruise Control (ACC) system. The core focus of this repository is the **model-based design of the switching logic**, which was derived using formal digital logic and Boolean minimization to ensure an efficient, hardware-ready architecture (e.g., for FPGA deployment).

The system was simulated and validated entirely within a **MATLAB/Simulink** environment.

---

## ⚙️ System Architecture & Physical Constraints
To prevent dangerous collisions and avoid rapid, unstable oscillation between the two controllers, the driving environment ahead of the vehicle is divided into three distinct physical zones based on the relative distance ($d\_rel$) to the leading vehicle:

* **Zone 1 (Z1 - Danger Zone):** $d\_rel < d\_safe$. The system must switch to ACC to maintain a safe following distance.
* **Zone 2 (Z2 - Buffer Zone):** $d\_safe \le d\_rel \le d\_safe + m$. A hysteresis buffer zone. The system maintains its current controller state to prevent high-frequency switching oscillation.
* **Zone 3 (Z3 - Safe Zone):** $d\_rel > d\_safe + m$. The path is clear, and the system defaults to standard CC.

---

## 🧠 Digital Logic Derivation

Rather than relying on complex, resource-heavy software branching, the zone constraints were translated directly into combinational digital logic. This approach is highly optimized for downstream HDL synthesis.

### 1. Defining the Boolean Variables
We map the physical distance inequalities and the current state to binary variables:
* **A:** $d\_rel < d\_safe$ (1 if true, 0 if false)
* **B:** $d\_rel > d\_safe + m$ (1 if true, 0 if false)
* **D:** Current Controller State (0 = CC active, 1 = ACC active)
* **y:** Output Switching Signal (0 = Switch to CC, 1 = Switch to ACC)

### 2. The Truth Table
Based on the physical zone rules, the following truth table dictates the system's behavior:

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

*(Note: A and B can never be 1 simultaneously due to the physical parameters, resulting in "Don't Care" (X) conditions).*

### 3. Boolean Minimization
Extracting the Sum of Products (SOP) from the truth table yields the initial Boolean expression for $y$:

$$y = \overline{A}\overline{B}D + A\overline{B}\overline{D} + A\overline{B}D$$

Using Boolean algebra, this expression is minimized for hardware efficiency:
1. Factor out $A\overline{B}$:
   $$y = \overline{A}\overline{B}D + A\overline{B}(\overline{D} + D)$$
2. Apply identity $(\overline{D} + D = 1)$:
   $$y = \overline{A}\overline{B}D + A\overline{B}$$
3. Factor out $\overline{B}$:
   $$y = \overline{B}(\overline{A}D + A)$$
4. Apply the distributive law of absorption $(\overline{A}D + A = D + A)$:
   $$y = \overline{B}(D + A)$$

### 4. Final Hardware Implementation Model
The minimized logic, **$y = \overline{B}(D + A)$**, controls the final output multiplexer of the system. 

The final control signal ($U$) sent to the vehicle's powertrain is mathematically represented as:
$$U = y \cdot ACC + (1 - y) \cdot CC$$

In a hardware context, this combinational logic efficiently drives a 2-to-1 multiplexer, selecting between the computed ACC torque and CC torque with minimal area overhead.

---

## 🛠️ Tools & Technologies
* **MATLAB / Simulink:** Used for dynamic system modeling, block diagram implementation of the boolean logic, and real-time driving scenario simulation.
* **Digital Logic Design:** Truth tables, Boolean minimization, and multiplexer-based hardware abstraction.
