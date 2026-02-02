# 8-bit Programmable Counter with Register-Based Interface

## 📌 Project Overview
This project features the design and verification of a **Programmable 8-bit Counter** developed as part of the academic curriculum at **Transilvania University of Brașov** (2025-2026). The module is a synchronous digital circuit that provides a highly configurable counting sequence, managed through a set of internal registers accessible via a standard bus interface.

### Key Features
* **8-bit Counting System:** Supports a range from 0 to 255 with configurable **Up/Down** directions.
* **Register-Based Management:** Fully controlled via an address map (CTL, COUNTER, LIMIT, DATA_IN) for easy integration with processors.
* **Programmable Clock Divider:** Supports frequency division factors of 1, 2, 4, or 8 to regulate counting speed.
* **Dynamic Threshold Control:** A dedicated `LIMIT` register triggers an `overflow` signal, with support for **Hold** or **Wrap-around** modes.
* **Parallel Load (W1C):** Instantaneous loading of values from `DATA_IN` using a Write-1-to-Clear mechanism for the control bit.
* **Asynchronous Reset:** Ensures a safe initial state (Counter at 0, Limit at 0xFF, disabled state).

---

## 🏗️ Block Diagram
The system is structured around four 8-bit internal registers, allowing for real-time configuration of counting parameters.

![Programmable Counter Block Diagram](./documentatie/imagini/schema1.png)

---

## 🔌 Interface Specifications

### Input Interface
| Signal Name | Width | Direction | Description |
| :--- | :---: | :---: | :--- |
| **clk_i** | 1 | Input | Clock signal for synchronization. |
| **rst_ni** | 1 | Input | Asynchronous active-low reset. |
| **valid_i** | 1 | Input | Validates a register access request (read/write). |
| **rd_wr_i** | 1 | Input | Operation type: 0 for Write, 1 for Read. |
| **addr_i** | 2 | Input | Target register address (00: CTL, 01: COUNTER, 10: LIMIT, 11: DATA_IN). |
| **d_in** | 8 | Input | Input data for register write operations. |

### Output Interface
| Signal Name | Width | Direction | Description |
| :--- | :---: | :---: | :--- |
| **count_o** | 8 | Output | Real-time current counter value. |
| **overflow_o**| 1 | Output | Pulses when the counter reaches the `LIMIT` threshold. |
| **d_out** | 8 | Output | Synchronous data output for register read requests. |

---

## ⚙️ Register Map

| Address | Register | Access | Description |
| :--- | :---: | :---: | :--- |
| **0x0** | **CTL** | R/W | Control bitmask: [7] Enable, [6] Mode (U/D), [5:4] Clock Div, [3] Continue at OVF, [0] Load. |
| **0x1** | **COUNTER** | R | Current counter state (Read-Only). |
| **0x2** | **LIMIT** | R/W | Sets the threshold for overflow generation (Default: 0xFF). |
| **0x3** | **DATA_IN** | R/W | Buffer for pre-loading values into the counter. |

---

## 🚀 Operational Logic & Priorities
The module implements a strict command hierarchy to ensure deterministic behavior:
1. **Reset (rst_ni):** Absolute priority; forces the system into the "IDLE" state.
2. **Load (LD bit):** If reset is inactive, a Load command overrides any ongoing counting.
3. **Enable (EN bit):** Counting is permitted only if this bit is set to 1.
4. **Clock Division:** The internal `aux_en` signal gates the counting process based on the selected division factor.

---

## 📈 Verification & Results
Verified through ModelSim/Questa simulation, covering:
* **Bus Interface Protocol:** Confirmed correct synchronous read/write operations for all registers.
* **Clock Division:** Validated counting at various speeds (1:1 up to 1:8).
* **Wrap-around & Hold:** Demonstrated correct behavior upon reaching the `LIMIT` value.
* **Start Past Limit Protection:** Internal logic detects and corrects values outside the valid range (e.g., forcing a wrap-around to 0x00 if starting above the limit in UP mode).

---

## 🎓 Author
* **Grigore Mihai-Alexandru**
* **Academic Year:** 2025 - 2026
* **Institution:** Transilvania University of Brașov