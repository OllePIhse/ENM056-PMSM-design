# ENM056 Electrical Machines – PMSM design for automotive traction

Course work from **ENM056 Electrical Machines – Design and Analysis**, Chalmers University of Technology, autumn 2025. Group 10. Olle Pettersson Ihse, MSc student in Electric Power Engineering.

This repository contains two projects from the course:

| Work | What it shows | Tools |
|---|---|---|
| [PMSM design assignment](#1-pmsm-design-assignment) | Analytical design of an 8-pole, 48-slot permanent-magnet synchronous machine for an electric vehicle: magnetic circuit, winding, d/q-axis parameters, losses and current-angle optimization | MATLAB ([`code/pmsm_design.m`](code/pmsm_design.m)) |
| [Induction machine computer lab](#2-induction-machine-dynamic-model-and-lab-validation) | Dynamic αβ/dq model of an induction machine, with parameters identified from lab tests and validated against measurements on a real machine | MATLAB/Simulink, machine lab |

**Skills demonstrated:** electrical machine design · magnetic equivalent circuits and B-H nonlinearity · winding design · dq-axis modelling and inductance calculation · loss and efficiency estimation · current-angle (MTPA-type) optimization · dynamic machine modelling in αβ/dq frames · parameter identification from no-load and locked-rotor tests · model validation against measurements.

---

## 1. PMSM design assignment

*Group report, grade 18. Full report: [`reports/PMSM_design_report.pdf`](reports/PMSM_design_report.pdf)*

### Specification
| Parameter | Value |
|---|---|
| Stator outer / inner diameter | 184 / 130 mm |
| Rotor outer / inner diameter | 128 / 60 mm |
| Stack length | 100 mm |
| Poles / slots | 8 / 48 (q = 2, double layer, coil pitch 5) |
| DC link | 650 V |
| Core material | SURA M250-35A electrical steel |
| Magnet | Br = 1.18 T, thickness 6.32 mm, width 17 mm |

### Step 1 – Magnetic circuit and magnet sizing
- **Magnetic equivalent circuit:** we modelled one pole of the machine (1/8 of it, by symmetry). It includes reluctances for the magnet, air gap, teeth, stator yoke and rotor yoke.
- **Load line:** the air-gap flux density is swept, the flux density in every iron section is calculated, and H is looked up from the measured B-H curve. Summing the MMF drops gives the nonlinear load line.
- **Operating point:** where the magnet's source line crosses the load line, the no-load air-gap flux is Φ₀ = 1.85 mWb, giving **B_gap ≈ 0.73 T**. That is inside the required 0.65–0.75 T band. The teeth run at about 1.68 T and the yoke at about 1.61 T, just below the saturation knee.
- **Sensitivity sweeps (±10 %):** these showed that **magnet width sets the air-gap flux**, while magnet thickness mainly moves the MMF of the operating point. So width was the parameter used to tune B_gap.

<p align="center">
  <img src="figures/design/core_and_airgap_load_lines.png" width="380" alt="Core and air-gap load lines">
  <img src="figures/design/BH_curve_operating_points.png" width="380" alt="B-H curve with operating points">
</p>
<p align="center">
  <img src="figures/design/magnet_thickness_sweep.png" width="380" alt="Magnet thickness sweep">
  <img src="figures/design/magnet_width_sweep.png" width="380" alt="Magnet width sweep">
</p>

### Step 2 – Winding design
- **Slot pitch:** 30° electrical, 7.5° mechanical.
- **Slot area:** 75.1 mm², with a Cu fill factor of at most 0.45.
- **Turns per coil:** **5**, set by the maximum phase voltage available from the 650 V DC link.
- **Strands per turn:** **5** parallel 0.813 mm strands, set by the slot area and fill factor.

### Step 3 – Parameters
- **Phase resistance:** Rs = 185.6 mΩ.
- **d/q reluctances:** calculated from the magnetic circuit. The d-axis flux has to pass through the magnet, which behaves almost like air.
- **Inductances:** that gives **Ld ≈ 0.2 mH and Lq ≈ 3 mH**, a strongly salient machine. The saliency adds reluctance torque on top of the magnet torque.

### Step 4 – Load point and current-angle optimization
At the current-density limit (Is,rms = 73.4 A) we swept the current angle and compared pure q-axis current (90°) with the optimum:

| | 90° | 120° (near max torque) |
|---|---|---|
| Electromagnetic torque | 62.9 Nm | **96.1 Nm** |
| Shaft power | 19.7 kW | **30.2 kW** |
| Terminal voltage | 336 V | 310 V |
| Efficiency | 0.92 | **0.95** |
| Power factor | 0.58 | **0.93** |

Copper loss is 1.50 kW and iron loss is 247 W (teeth plus yoke, using a Steinmetz-type hysteresis and eddy-current model), at an electrical frequency of 200 Hz.

Adding negative d-axis current uses the saliency (Lq > Ld) for reluctance torque. That gives **53 % more torque from the same current** and a much better power factor.

<p align="center">
  <img src="figures/design/torque_voltage_vs_current_angle.png" width="760" alt="Torque and terminal voltage vs current angle">
</p>

### Code
[`code/pmsm_design.m`](code/pmsm_design.m) runs the whole design chain section by section, from load line, source line and intersection, through the sensitivity analysis, winding design, R/L calculation and load point, to the current-angle sweep. It started from the course's template script, and our group wrote most of it (about 530 of 570 lines are new or changed). It reads the B-H curve of the core material from [`code/SURA M250-35A - BH Curve @ 50 Hz.tab`](code/), course-provided data. Run it in MATLAB from the `code/` folder.

---

## 2. Induction machine dynamic model and lab validation

*Computer lab, presented 20 October 2025. Slides: [`reports/Induction_machine_computer_lab_presentation.pdf`](reports/Induction_machine_computer_lab_presentation.pdf)*

### Parameter identification
No-load and locked-rotor tests on the lab machine gave the equivalent-circuit parameters:

| Rs | Rr′ | Lsl = Lrl′ | Lm |
|---|---|---|---|
| 1.467 Ω | 1.027 Ω | 7.95 mH | 116.1 mH |

### Dynamic model
The machine was modelled with the stator and rotor voltage equations in the stationary αβ frame, flux linkages, electromagnetic torque and mechanical dynamics. It was then transformed to a rotor-flux-oriented dq frame. The simulation covers a direct-on-line start, a load step and unloading.

<p align="center">
  <img src="figures/induction-machine-lab/simulation_overview.png" width="760" alt="Simulated voltages, currents, torque, speed and power">
</p>

### Comparison with measurements
- **Starting current:** measured inrush was about 100 A, roughly 11 × rated current, which is higher than simulated. The model uses constant inductances, but in reality **saturation of the leakage flux paths** lowers the leakage inductance at high current.
- **No-load power:** measured active power was about 0.4 kW, while the model gives about 0. The model leaves out **iron, stray-load and friction/windage losses**.
- **Speed under load:** the measured speed is slightly higher than simulated. The rotor resistance comes from the locked-rotor test at 50 Hz rotor frequency, but under normal load the rotor frequency is only a few Hz, so there is **less skin effect** and a lower effective rotor resistance.
- **Inertia study:** reducing the inertia to 25 % made the start about 4 times faster, with slightly more oscillation before steady state.

<p align="center">
  <img src="figures/induction-machine-lab/simulation_vs_measurement.png" width="760" alt="Simulation vs measurement and dq currents">
</p>

---

## Credits
Group 10: Ajeesh Chaliparambil Ajayan, Olle Pettersson Ihse, Matthew Joseph Fulop, Nour Aldin Abo Saleh.

Course: ENM056 Electrical Machines – Design and Analysis, Department of Electrical Engineering, Chalmers. The design script started from the course's template, and the B-H data is course material.
