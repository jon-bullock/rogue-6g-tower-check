# Setup

jon-bullock. How to install this folder and Sionna so the trial window can run.

This folder is a MATLAB simulation. A phone checks a tower with a stored radio fingerprint and a predicted path before it connects. MATLAB builds the 5G waveform and trains the two networks. Sionna RT builds the radio paths when the channel is Sionna. The open-field channel, MATLAB propagate, does not start Sionna.

`Beginner_Guide.md` is the first run after this setup. `User_Guide.md` is the shorter window note. `Command_Line_Guide.md` is the same work from the Command Window.

## What you need

- Windows.
- MATLAB R2026b.
- 5G Toolbox. The waveform uses `nrWaveformGenerator`, `nrPSS`, and `nrSSS`.
- Deep Learning Toolbox. Training uses `trainnet`.
- Python 3.10 or newer. This copy was run on Python 3.13.12.
- An NVIDIA GPU and a current NVIDIA driver. Sionna RT 2.2.0 uses the Mitsuba CUDA backend for the city meshes. The CPU backend is optional.

Communications Toolbox is not required. Noise is added by a local function.

The folders `Autoencoder_Data` and `Geometric_bearing_data` already hold trained networks, so a first trial can load those files. Training again replaces the file that call writes.

## 1. Get this folder

Clone the repository and open the `Matlab` folder. Every script in this guide is run with that folder as MATLAB's current folder, so MATLAB can see the `+towercheck` package.

## 2. Build the Sionna environment

MATLAB looks for this program:

```text
%USERPROFILE%\sionna-env\Scripts\python.exe
```

On this machine that is `C:\Users\<you>\sionna-env\Scripts\python.exe`. Create the environment there.

In PowerShell:

```powershell
py -3 -m venv "$env:USERPROFILE\sionna-env"
& "$env:USERPROFILE\sionna-env\Scripts\python.exe" -m pip install --upgrade pip
& "$env:USERPROFILE\sionna-env\Scripts\python.exe" -m pip install "sionna-rt==2.2.0"
```

`py -3` uses the installed Python 3. If that command is missing, install Python 3.10 or newer from [python.org](https://www.python.org/downloads/windows/) and run the three lines again.

`sionna-rt==2.2.0` installs Mitsuba 3.9.1 and Dr.Jit 1.5.0 with it. Those are the versions this folder calls.

To keep the environment somewhere else, set `SIONNA_PYTHON` to the full path of that environment's `python.exe`, then open a new MATLAB session:

```powershell
setx SIONNA_PYTHON "D:\tools\sionna-env\Scripts\python.exe"
```

## 3. Check that Sionna imports

```powershell
& "$env:USERPROFILE\sionna-env\Scripts\python.exe" -c "import sionna.rt as rt; print(rt.__version__)"
```

The print is `2.2.0`.

A line that says `jitc_llvm_init(): LLVM API initialization failed` means the CPU backend is not installed. Leave it. The CUDA backend is what the city scenes use, and the import still succeeds when the NVIDIA driver is in place.

Do not load this library with MATLAB `pyenv`. A trial starts `python.exe` in its own process. An in-process import aborts MATLAB, and an out-of-process import hangs.

## 4. Open the trial window

In the MATLAB Command Window, set the current folder to this folder and open the window:

```matlab
cd("C:\path\to\Matlab")
openTrialGui
```

Replace `C:\path\to\Matlab` with the folder you cloned.

`openTrialGui` closes an old trial window and loads the files on disk. After a change to these files, close the old window and run `openTrialGui` again.

Channel **MATLAB propagate** does not start Sionna. Channel **Sionna** does. The first walkthrough in `Beginner_Guide.md` runs the open field on MATLAB propagate, then San Francisco on Sionna.

## 5. Check one Sionna path

With the current folder still set to this folder:

```matlab
towercheck.sionnaPaths([0 0], [200 400], "empty", 0, 0)
```

That starts the Sionna Python and asks for the path from `[0, 0]` to `[200, 400]` on the empty scene, both at height 0. The straight-line distance is 447.214 m. A missing `python.exe` stops here with the path it looked for. Build the environment in section 2, or set `SIONNA_PYTHON`, and run the line again.

## Where the trained files are

| File | What a trial loads |
| --- | --- |
| `Autoencoder_Data/enrolled.mat` | MATLAB enrollment |
| `Autoencoder_Data/enrolled_sionna_<scene>.mat` | Sionna enrollment for that scene |
| `Geometric_bearing_data/geom_network_<scene>.mat` | Geometric tower network for that scene |

`<scene>` is a name such as `empty`, `etoile`, `munich`, `florence`, or `san_francisco`. The full list is in `Command_Line_Guide.md`.

**Rebuild autoencoder** and **Enroll bearing** train those files again. Each button replaces the file it writes. San Francisco training searches the city mesh and then trains for many epochs. Leave the progress popup open until the status line says the file is saved.
