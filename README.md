# README

# Monte Carlo Pi Visualizer

This project estimates the value of π using a Monte Carlo method, then generates two visualizations:
1. A quarter-circle scatter plot of sampled points (with in-circle vs out-of-circle points in different colors).
2. An error plot that shows how the estimate of π converges over time with different random seeds.

The workflow combines:
- A provided C program (monte_carlo.c) that prints running π estimates and sample coordinates.
- A Bash plotting script (plot.sh) that parses and reshapes output data.
- Gnuplot to render the final figures as PDFs.

The goal is to practice UNIX tooling, Bash scripting, C program comprehension, and scientific plotting automation.

--------------------------------------------------------------------------------

## High-Level Flow

1. Build the executable for the Monte Carlo estimator from monte_carlo.c using the Makefile.
2. Run the estimator with a given number of random samples and (optionally) a custom seed.
3. Capture that output into .dat files.
4. Use the Bash script (plot.sh) to:
   - Slice and clean the relevant columns.
   - Generate formatted data files for plotting.
   - Call gnuplot twice:
     - Once to draw the quarter-circle with colored points.
     - Once to plot convergence / error across multiple seeds.
5. View the resulting PDF plots (monte.pdf, figure3.pdf).

--------------------------------------------------------------------------------

## Files

monte_carlo.c
- C program that estimates π using a Monte Carlo method.
- Repeatedly generates random points (x, y) in a unit square, checks whether they land inside the unit quarter-circle.
- Prints running statistics: the point coordinates, whether each point was in the circle, and the current π estimate.

plot.sh
- Bash script that:
  - Runs monte_carlo with chosen parameters (sample count and/or seed).
  - Extracts only the needed columns (x, y, in-circle flag, running π approximation).
  - Removes headers and formats data into .dat files.
  - Calls gnuplot to generate:
    - A scatter plot of points, colored by in/out of circle.
    - An error curve showing |π_estimate - π_actual| over increasing numbers of points, possibly for several different seeds.

Makefile
- Automates compilation of the Monte Carlo C program.
- Provides make and make clean targets.
- Ensures a reproducible build environment for the estimator.

DESIGN.pdf
- Initial design plan.
- Explains goals of the assignment:
  - Get comfortable with UNIX command line.
  - Understand the provided Monte Carlo estimator code in C.
  - Learn the basics of Bash scripting and Gnuplot.
- Describes how data will be captured, cleaned, and plotted. (Source: DESIGN.pdf)

WRITEUP.pdf
- Final writeup / reflection.
- Documents challenges in learning Bash, awk, tail, gnuplot, and command-line data manipulation.
- Explains how each of the two required plots was actually produced.
- Describes attempts at automating multi-seed error plotting and what ended up being done manually. (Source: WRITEUP.pdf)

README.md
- Short usage guide for building the program, running it with different flags, and generating plots. (Source: README.md)

--------------------------------------------------------------------------------

## How the Monte Carlo Estimator Works

Basic idea:
- Consider a unit square in the first quadrant: 0 <= x <= 1, 0 <= y <= 1.
- The quarter of a unit circle of radius 1 fits inside that square.
- The area of that quarter-circle is (π * r^2) / 4 = π / 4.
- So, (points inside quarter-circle) / (total points) ≈ π / 4.
- Solve for π: π ≈ 4 * (inside / total).

The program:
1. Generates N random (x, y) points in [0,1] × [0,1].
2. Checks if x^2 + y^2 <= 1.
   - If yes, that point is "inside".
3. Tracks how many points so far are inside.
4. After each sample, prints:
   - x, y
   - Flag (1 if inside, 0 if outside)
   - Running approximation of π so far.

Because it prints after every sample, you get a live convergence trace of π.

--------------------------------------------------------------------------------

## Plot 1: Quarter-Circle Scatter

Goal:
- Plot all sampled (x, y) pairs (for example using 2500 points).
- Color each point:
  - Blue if it's inside the quarter-circle.
  - Red if it's outside the quarter-circle.
- Overlay an arc of radius 1 to show the theoretical boundary.

How data is prepared (as described in DESIGN.pdf and WRITEUP.pdf):
1. Run: ./monte_carlo -n 2500 > monte.dat
2. Extract columns for x, y, and in/out flag using awk.
3. Strip header rows with awk or tail.
4. Feed this cleaned .dat file to gnuplot.
5. Gnuplot draws:
   - Red and blue dots representing classification for each point.
   - The theoretical quarter-circle boundary.

Result:
- A visual confirmation that points are uniformly sampled in a square.
- Points inside the curve cluster under the arc.

--------------------------------------------------------------------------------

## Plot 2: Error Convergence

Goal:
- Show how close the running estimate of π is to actual π as we increase the number of samples.
- Compare multiple runs with different seeds.

Process (summarized from WRITEUP.pdf):
1. Run ./monte_carlo multiple times using different random seeds.
2. For each run, log the running error after each sample:
   error = |π_estimate - π_actual|
3. Create .dat files (one per seed) with "sample_number vs error".
4. Use a gnuplot script section in plot.sh to:
   - Plot all error curves together.
   - Use a logarithmic or scaled x-axis (the x-axis ticks increase by powers of two).
   - Title and label the graph.
5. Output the final PDF (for example figure3.pdf).

Result:
- You see that more samples generally reduces error, but randomness can cause temporary spikes.
- You can compare stability between different seeds.

--------------------------------------------------------------------------------

## Usage

Step 1. Build:
make clean
make

Step 2. Run the Monte Carlo estimator:
./monte_carlo
This runs with default parameters.

Optional flags:
./monte_carlo -n 3000
Runs with 3000 random points.

./monte_carlo -r 50
Runs with default number of points but fixes the random seed to 50.

Step 3. Generate plots:
./plot.sh
This will:
- Produce the quarter-circle plot (for example saved as monte.pdf).
- Produce the error convergence plot (for example saved as figure3.pdf).

--------------------------------------------------------------------------------

## What You Learn (based on DESIGN.pdf and WRITEUP.pdf)

- How to compile and run a C program from the terminal.
- How Monte Carlo sampling can approximate π.
- How to manipulate program output using shell tools (awk, tail, redirection).
- How to prepare data for plotting in Gnuplot (clean columns, remove headers).
- How to script the entire pipeline in Bash so it becomes one reproducible workflow.
- How to generate technical plots automatically, not manually in a GUI.

