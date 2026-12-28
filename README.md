TESS Astronomical Transit Signal Detector

An FPGA-Oriented Astronomical Signal Processing Project

---

Overview

This project explores the application of digital hardware design and signal processing to astronomical photometry data.

Using real observations from NASA's Transiting Exoplanet Survey Satellite (TESS), a simple threshold-based detector was designed in Verilog to identify consecutive low-brightness intervals in a stellar light curve.

The project combines Python-based data acquisition, MATLAB signal preprocessing, Verilog RTL design, simulation and logic synthesis.

Project Workflow

1. Acquire astronomical photometry data from TESS.
2. Preprocess and normalize the light curve using MATLAB.
3. Quantize the processed signal into 12-bit digital samples.
4. Export the samples into a memory file.
5. Apply a Verilog threshold-based event detector.
6. Simulate the design using Icarus Verilog.
7. Examine the RTL design through Yosys synthesis.

Dataset

- Mission: NASA TESS
- Target: Pi Mensae
- TIC ID: 261136679
- Sector: 1
- Cadence: 120 seconds
- Data product: PDCSAP_FLUX
- Source: "MAST Portal" (https://mast.stsci.edu/portal/Mashup/Clients/Mast/Portal.html)

The PDCSAP flux data is processed photometric data, not raw detector voltage.

Tools Used

- Python: Astronomical data acquisition using Lightkurve
- MATLAB R2018a: Signal preprocessing and visualization
- Verilog: RTL detector design
- Icarus Verilog: Functional simulation
- Yosys: RTL synthesis

Signal Processing

The MATLAB preprocessing stage includes:

- Invalid sample removal
- Spacecraft jitter interval exclusion
- Flux normalization
- Moving-median baseline correction
- Robust outlier removal
- 12-bit signal quantization

The processed signal is compared against a digital threshold corresponding to a brightness level 150 ppm below the normalized baseline.
<img width="1920" height="1080" alt="detrended light curve" src="https://github.com/user-attachments/assets/5e159c57-c48a-4084-b066-d00acc1024b1" />
<img width="1920" height="1080" alt="phase-folded graph" src="https://github.com/user-attachments/assets/27ffd049-21e7-43e6-a176-8be7521d8975" />

Verilog Implementation

The detector monitors incoming 12-bit brightness samples.

It uses:

- A threshold comparator
- A consecutive low-sample counter
- Event start-index tracking
- Minimum-duration qualification
- Event-valid output signalling

A qualifying event is reported when the signal returns above the threshold after at least 30 consecutive low samples.

Simulation Results

Parameter| Result

Processed samples| 16,171

Digital threshold| 1898

Minimum event duration| 30 samples

Qualifying intervals detected| 1

Event start index| 12,726

Event duration| 30 samples

At 120-second cadence, the detected interval corresponds to approximately one hour.

The MATLAB interval analysis and Verilog simulation agreed on the reported start index and duration.

Synthesis Results

Yosys successfully synthesized the RTL design.

- Generic logic cells reported: 15
- Synthesis status: Completed without errors.

These are generic synthesis cells, not FPGA LUT counts or physical area measurements.
<img width="1920" height="1080" alt="yosys synthesis png" src="https://github.com/user-attachments/assets/ca2ac1de-d82e-48af-b5c1-4e5bc2c877f0" />

Project Limitations

This is an FPGA-oriented RTL design and simulation, not a physical FPGA implementation.

The detector uses a fixed threshold and consecutive sample duration criterion. The detected interval is a transit-like brightness event and is not an independent confirmation of an exoplanet transit.

The phase folded visualization uses published orbital period and epoch information.

Future Improvements

- Implement the detector on a physical FPGA board.
- Explore more robust event-detection algorithms.
- Improve noise handling and threshold selection.
- Extend the system to process additional astronomical light curves.

---

A Note from Me

This is my first small step towards building computational and electronic systems for scientific instrumentation. 🚀

I'm still learning and exploring this field. Suggestions, feedback and constructive criticism are always welcome! 🩷


