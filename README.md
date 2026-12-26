# FPGA Digital Watch — ELEN20006

**University of Melbourne | Digital systems coursework | SystemVerilog | DE1-SoC FPGA**

[Back to Engineering Portfolio](https://github.com/BachNguyen2004/Engineering-Portfolio)

## Project overview

This university coursework project explores digital timekeeping on an FPGA through modular SystemVerilog register-transfer-level (RTL) design. The repository contains watch, stopwatch and countdown timer implementations, together with a multi-mode timepiece and display-brightness control.

My coursework focused on developing and integrating digital logic modules in the supplied laboratory environment, working with clock-derived timing, counters, state-based control, button inputs and seven-segment displays.

The project uses a course-provided starter repository, board wrapper, development environment, documentation and verification infrastructure. Those materials are not represented as my individually authored work.

## Selected design features

| Feature | Implementation |
|---|---|
| Digital watch | 24-hour timekeeping using cascaded, editable hours, minutes and seconds counters; manual time adjustment and flashing edit fields |
| Stopwatch | Start/stop control, elapsed-time counting with centisecond resolution, and lap snapshot display |
| Countdown timer | Editable hours/minutes/seconds, start/stop control, cascaded countdown and stop-at-zero logic |
| Multi-mode timepiece | Switch-based selection between watch, stopwatch and timer, with selected button and display signal routing |
| Display brightness | PWM-based brightness selection and preservation of application display blanking |
| User interface | Synchronous buttons, switches and six seven-segment displays through the DE1-SoC board interface |

## System architecture

The design uses a nominal 50 MHz board clock and parameterised timing modules. The timepiece controller instantiates the three timing applications in parallel, routes button input to the selected mode and multiplexes the corresponding display output. A brightness wrapper adds PWM display blanking.

```mermaid
flowchart TD
    CLK["50 MHz clock and button/switch inputs"] --> B["Brightness timepiece wrapper"]
    B --> T["Multi-mode timepiece"]
    T --> W["Watch"]
    T --> S["Stopwatch"]
    T --> C["Countdown timer"]
    W --> M["Selected mode output"]
    S --> M
    C --> M
    M --> P["PWM brightness / blanking"]
    P --> D["Decimal display driver / seven-segment outputs"]
```

*Functional overview of the integrated timepiece design, not a physical wiring diagram or an assertion that the current board wrapper selects this design by default.*

## Source code highlights

| Module | Purpose |
|---|---|
| [user_top_watch_v4.sv](rtl/user_top_watch_v4.sv) | Editable digital watch and cascaded timekeeping |
| [user_top_stopwatch_v1.sv](rtl/user_top_stopwatch_v1.sv) | Stopwatch control and lap capture |
| [user_top_timer_v1.sv](rtl/user_top_timer_v1.sv) | Editable countdown timer |
| [user_top_timepiece_v1.sv](rtl/user_top_timepiece_v1.sv) | Application integration and mode selection |
| [user_top_brightness_timepiece.sv](rtl/user_top_brightness_timepiece.sv) | Brightness control wrapper for the integrated timepiece |
| [editable_counter.sv](rtl/editable_counter.sv) and [editable_countdown.sv](rtl/editable_countdown.sv) | Reusable counter logic |
| [stopwatch_control.sv](rtl/stopwatch_control.sv) and [snapshot_mux.sv](rtl/snapshot_mux.sv) | State-based control and display snapshot |
| [pwm_generator.sv](rtl/pwm_generator.sv) and [restartable_rate_generator.sv](rtl/restartable_rate_generator.sv) | Parameterised timing and PWM |
| [top_de1_soc.sv](rtl/top_de1_soc.sv) | Course-provided board interface and display connection |

## Development and verification environment

The course-provided test and development framework supports SystemVerilog simulation, linting and formal property checking:

- **Icarus Verilog + cocotb/pytest:** simulation-based tests.
- **Verilator:** linting.
- **Yosys + SymbiYosys:** synthesis tooling and formal property checks.
- **VS Code Dev Containers:** reproducible development setup.

The repository includes [automated tests](tests/README.md), [formal verification configurations](sby/README.md) and [manual waveform testbenches](tb/README.md). These are existing verification resources, not evidence that all tests currently pass. No new test execution, FPGA synthesis or hardware demonstration was performed for this README update.

### Quick start

1. Install VS Code, Docker Desktop, Git and the VS Code Dev Containers extension.
2. Clone this repository and start Docker Desktop.
3. Open the repository in VS Code and select **Reopen in Container**.
4. Review the source in `rtl/` and the test documentation before running the supplied verification tools.

From the repository root inside the configured container, the course documents describe running the automated tests with:

```sh
pytest
```

For an example formal check:

```sh
sby -f sby/up_down_counter_rst.sby
```

The current `rtl/top_de1_soc.sv` still instantiates the course's default `user_top` module. To use the integrated timepiece on the board, the appropriate top-level design must be selected in the wrapper and built and verified in the FPGA toolchain. No RTL or board configuration was changed during this documentation update.

## Repository structure

| Directory | Contents |
|---|---|
| [rtl/](rtl/) | SystemVerilog module implementations |
| [tb/](tb/) | Manual testbenches for waveform debugging |
| [tests/](tests/) | Course-supplied automated pytest and cocotb tests |
| [sby/](sby/) | Course-supplied formal verification configurations and assertions |
| [templates/](templates/) | Starter templates |
| [demos/](demos/) | Course example designs |
| [docs/](docs/) | Course assignment documentation (Part 1 v1.3 and Part 2 v1.0) |
| [.devcontainer/](.devcontainer/) | Development container configuration |

## Technical skills demonstrated

SystemVerilog RTL · FPGA digital logic · Parametric counters · Clock-derived timing · Finite state machines · Modular design · PWM · Multiplexing · Simulation and verification workflow

## Academic context and attribution

This project was completed as university coursework for ELEN20006. The original course starter repository identifies Project Version 1.3, released 2 May 2026. The supplied templates, assignment material, board infrastructure and test framework retain their original academic attribution. Student implementation work is located in the RTL directory; the entire repository is not represented as original student-authored software, and no new licence for course materials is implied.

For setup issues, first confirm Docker is running and the dev container is active. If dependencies are unavailable or behaviour is unexpected, rebuild the container using VS Code. Keep backups of your RTL work and follow the course's instructions when updating its starter environment.
