# User guide

jon-bullock. How to run the current tower check from the `Matlab` folder. `Beginner_Guide.md` is the click-by-click first run: MATLAB Trial 2 and Trial 3, then San Francisco Trial 2 and Trial 3, after the autoencoder and the tower network are trained.

The phone compares a new capture with a stored fingerprint and a stored tower network, then accepts or rejects the tower before it connects. The window, the plain script, and the live script call the same functions.

## What has to be in place

Open MATLAB R2026b and set the current folder to this `Matlab` folder. The package is `+towercheck`, and MATLAB finds it only when this folder is current.

5G Toolbox supplies `nrWaveformGenerator`, `nrPSS`, and `nrSSS`. Deep Learning Toolbox supplies `trainnet` for the autoencoder and for the tower network. Noise is added by a local function, so Communications Toolbox is not required. The 6G Exploration Library is installed on this machine. This check does not call it.

Sionna RT 2.2.0 runs from the Python environment in `SETUP_README.md`. MATLAB starts that Python when the channel is Sionna. It does not use `pyenv` for this library. A MATLAB-propagate trial does not need Sionna.

## Start the window

In the command window, from this folder:

```matlab
openTrialGui
```

That closes an old trial window, clears loaded functions, and opens the window from the files on disk. After any change to these files, close the old window and run `openTrialGui` again. A window that is already open keeps the functions it loaded.

`Test_autoencoder.m` and `Test_autoencoder_Live_Script.mlx` are the same trials in script form. Run a live-script section from the Live Editor. The menus in the live script are part of that file. Regenerating the live script clears those menus.

## The usual order

The window opens on Different data and Random wake-up. `Beginner_Guide.md` sets Enrolled data and Fixed frame for the first pass. Save scene defaults and Path settings sit under the location table. The saved path file turns every path type on and sets max depth to 5. The saved signal is 10 MHz at 30 kHz, Case C.

1. Set Channel, Scene, Tower network, Path settings, and Signal settings. Tower network starts on Selected scene.
2. Check the Observer rows and the Legitimate row, then press **Save scene defaults** for a Sionna scene. Rebuild autoencoder uses those saved rows.
3. Press **Rebuild autoencoder**. MATLAB propagate writes `enrolled.mat` from the Observer rows in the table. On Sionna, **This scene** trains the scene selected in the Scene menu, and **Choose scenes** lists every scene, including Empty, as a checkbox. The saved scenes start checked. A click checks or clears that one scene. Each trained scene writes `Autoencoder_Data/enrolled_sionna_<scene>.mat`. `enrolled.mat` stays in place. The progress line names the scene and the step, such as Step 2 of 4. The log prints each pass line. The popup closes when the rebuild finishes or stops. This button trains the autoencoder. A later Sionna trial loads the file for the scene in the Scene menu.
4. Press **Enroll bearing** with Channel set to Sionna and a scene selected. The dialog asks for the UE count and the rogue-tower count. The defaults are 300 and 16. The UE count is a whole number of at least 5. The rogue count is a whole number of at least 16, and one more rogue is always drawn and left out. Cancel leaves every file unchanged. OK places phones 1.5 m above the street, skipping roofs, and places rogue towers on the street. Every rogue antenna, including the neighbor and the left-out tower, is at the legitimate tower's own antenna height. One more street site, 200 to 400 m from the tower, stays in the fit. It records those sites with no noise and fits the geometric tower network. The result is `Geometric_bearing_data/geom_network_<scene>.mat`. Both enrollment files stay as they are. The popup names the phone placement, each recorded tower, and the network training.
5. Set Enrollment to the autoencoder file you want. Set Tower network to Selected scene, or to another saved network.
6. Choose a trial and press **Run this trial**.

A Sionna trial prints which autoencoder file it loaded, the pass line, the tower-network file, and the scene and tower that network was trained on. Selected scene with no saved file prints "Tower network missing." A manual choice whose file is missing names that missing file. MATLAB propagate prints the network stored inside the enrollment file and does not load a scene file.

## Settings you can change

`GUI_Guide.md` lists every field, the allowed range, the value saved in this folder, and a filled-in example. The ones that change the recording are Path settings and Signal settings. Tower network changes only the score.

**Tower network** is enabled when Channel is Sionna. Selected scene loads `Geometric_bearing_data/geom_network_<scene>.mat`. Another entry loads that scene's saved network while the Scene menu still builds the recording. The menu lists every scene file in that folder. A missing file keeps the straight-line delay and direction.

**Path settings** is the Sionna search used by a trial, a rebuild, and Open scene. It is under the location table, and it turns on when Channel is Sionna. The popup has six boxes and a Max depth spinner from 0 to 5.

| Box | Ray it adds | Name in the log |
| --- | --- | --- |
| Direct path | Line of sight, zero interactions | `direct path` |
| Specular reflection | Mirror bounce | `Wall bounces` |
| Diffuse reflection | Scattered bounce | `Wall bounces` |
| Refraction | Ray through a surface | `Refraction` |
| Diffraction | Bend at a corner or wedge | `Corner bend` |
| Edge diffraction | Bend at an edge | `Corner bend` |

Max depth is the most interactions one ray may contain. A direct path has zero. A single bounce has one. Depth 0 keeps the direct path when that box is checked. Depth 2 allows up to two interactions. Depth 5 allows up to five.

OK writes `Settings/path_settings.json` and uses that search for the trial, the rebuild, and Open scene. Cancel leaves the previous search. The saved file checks every box and sets max depth to 5, so a Sionna log opens with:

`Sionna paths: direct on, specular on, diffuse on, refraction on, diffraction on, edge diffraction on, max depth 5.`

Enroll bearing sets every path type on and max depth to 5 for the training recordings, then restores the search that was already in the window. It does not write `path_settings.json`.

**Example.** Channel Sionna, Scene street canyon, leave Path settings as saved, and run Trial 2. The log names the depth-5 search, then lists the rays it found for each phone. To hear a shorter list, open Path settings, clear Diffuse reflection and Refraction, and press OK. The next log says `diffuse off, refraction off`. A script that never loads the saved file keeps the built-in search: direct path, specular reflection, and diffraction on, max depth 2.

**Signal settings** builds the waveform. The saved file is 3.5 GHz, cell 42, offset 150 Hz, 10 MHz at 30 kHz, Case C, period 20 ms. The legitimate radio is offset 150 Hz, amplitude imbalance 0.04, phase imbalance 3 degrees, nonlinearity 0.02. Trial 5's radio is offset −400 Hz, amplitude imbalance 0.15, phase imbalance −8 degrees, nonlinearity 0.08. Choose `10 MHz, 15 kHz, 52 RB, Case A`, set the legitimate offset to 200 Hz, and press OK. The next log reads `Signal: 3.500 GHz, cell 42, offset 200 Hz, 10 MHz at 15 kHz, Case A, period 20 ms.` Rebuild autoencoder on that channel before you treat the pass line as the new radio. The ranges for frequency, cell ID, period, and the two radios are in `GUI_Guide.md`.

**Data, wake-up, and places.** Different data, the window default, keeps the SSB and changes the PDSCH and PDCCH. Trial 2 prints `Waveform rms difference 1.380`. Random wake-up, also the default, prints a recording start such as `608830`. On the open field, type east 250 on UE1 and Trial 2 scores `[250, 400]`. Rogue off the line on the saved street-canyon list is about `[50.06, 22.26]`, height 22.3 m. Type 25 in the Height cell of Rogue on the line and Trial 3 transmits the on-line copy from 25 m. East and north of that row stay put. Closer rogue and Rogue off the line take a typed height the same way. Seed 3 with Random locations places the four phones at `[126, 462]`, `[−264, 166]`, `[639, 744]`, and `[−512, −289]`.

## What each trial is for

The location table is shared. Switching the trial does not move the phones.

- **Trial 2, legitimate tower, phone moves.** The Legitimate row transmits. Each UE row is scored three times. Table locations uses the UE rows. Random locations draws four phones at height 0 from the seed and still uses the legitimate sites in the table.
- **Trial 3, copied waveform at another site.** The rogue transmits the same waveform from another place. The tower chance, and the older path score, are predicted toward the legitimate site. A copy at the wrong place should fail when the chance is below one half, or when the older direction or delay disagrees.
- **Trial 4, both transmitters.** The legitimate tower and the rogue off the line transmit together. The phone hears the sum.
- **Trial 4b, adversary turned down.** The same two transmitters, with the rogue scaled from full power down through 0.03. The scale and the rogue site are chosen for the first phone and then reused.
- **Trial 5, other radio at the legitimate site.** The transmitter is the other analog radio, at the legitimate site. The path can pass. The fingerprint should fail when that radio's leftover is outside the enrolled radio.
- **Closer copy.** A rogue on the same ray inserts delay aimed at the first phone. A phone on that outward ray can still accept. That hole is still open.
- **1000 UE Test.** The selected scene draws 1000 phones from the Seed menu. Each phone is scored once from the legitimate tower and once from the Rogue off the line row, at the east, north, and height in the table. Both scores use the legitimate tower. A city phone is 1.5 m above the street. The empty scene is a 1000 m square centered on the tower, with every phone at 1.5 m. The table shows reached, autoencoder, bearing, and both. The phone rows and two maps are written to `Results_1000_UE`. The same scene and seed replace that CSV and those maps.

Data chooses the carrier. Enrolled data is the carrier the models were fit on. Different data keeps the SSB and the analog radio and changes the PDSCH and PDCCH. Enrollment does not use that second carrier.

Wake-up chooses the recording start. Fixed frame starts at subframe 0, which is how enrollment is recorded. Random wake-up starts at a sample inside the repeating waveform. The search finds the PSS, and the recording start is removed, so the scored delay stays the flight time.

## How to read a row

With a geometric tower network, the log prints one line per capture:

`Autoencoder 0.190, tower chance 0.996, geometric, Accepted`

The autoencoder number passes at or below the pass line printed for that file. The tower chance passes at or above one half. `geometric` means the saved scene network supplied that chance. The expected tower is the known legitimate site.

Accepted means the autoencoder, the tower chance, and the early-arrival bound all passed. Any other check name is a reject. Path failed means the chance is below one half. When two checks fail, the name says both. Bearing network missing means no geometric network was loaded and the older straight-line window was not used. The results table colors a passing cell green and a failing cell red. A check that names the autoencoder turns that cell red. A check that names the path, or says the bearing network is missing, turns the path cell red. Early arrival alone leaves the autoencoder cell and the path cell green and turns the Check cell red. A missing arrival stays uncolored and is Not scored. The rest of the trial still runs.

When no geometric network is loaded, the same line uses the older path score:

`Autoencoder 0.469, path 0.005, direct, Accepted`

That path number passes at or below 6. `direct` means both antenna pairs sat inside the straight-line window of the Legitimate row. `network` means the older bearing network supplied the delay and the four sines. The word `direct` on a score row is that window. It is separate from the path list, which says whether Sionna found a line of sight from the transmitter that was on the air.

## How the training phones are chosen

Enroll bearing draws phones evenly inside the selected scene's bounding box, with seed 22. Each kept phone is 1.5 m above the street. A street or a hillside is one surface. A roof is a column whose next surface is more than 2.5 m below, and that column is skipped. The same scene and the same UE count redraw the same phones. A point is kept when an upward ray from the phone hits nothing, and at least one of eight horizontal directions, capped at 80 m, reaches 20 m. A hit on upward-facing ground is the hillside, so that direction does not count as a wall. A phone under an overhang, or boxed in by walls, is dropped. The draw stops when the UE count is filled, or after 200,000 tries.

Those phones are the training set. They are separate from the UE rows in the location table. The four clustered test sets used in the earlier Etoile study are not the training draw. On Etoile the street is at 0 m, so the phones stay at 1.5 m. A San Francisco draw of 8 phones, seed 22, landed from 10.0 m to 65.8 m. The larger San Francisco checks, on clustered phones and on a uniform draw, are recorded in `PROJECT_LOG.md`.

Rogue towers are a separate uniform draw on the street, seed 97. A roof column is skipped. Each site sits more than 50 m from the legitimate tower and from the other rogue sites. Every rogue antenna, including the neighbor and the left-out tower, is at the legitimate tower's own antenna height. A street within 0.3 m of that height is skipped. The count you type is the number of street towers in the fit. One more site, 200 to 400 m out, stays in the fit. One extra site is recorded and left out. The location-table rogues stay where you typed them.

## Files the run writes

| File | What it holds |
| --- | --- |
| `Autoencoder_Data/enrolled.mat` | MATLAB autoencoder. A network inside this file is what MATLAB propagate scores. |
| `Autoencoder_Data/enrolled_sionna.mat` | Copy of the last scene other than Empty. Empty loads `enrolled_sionna_empty.mat`. The copy on disk is floor and wall, pass line 0.886. Enroll bearing leaves this file in place. |
| `Autoencoder_Data/enrolled_sionna_<scene>.mat` | Sionna autoencoder for that scene, including Empty. A named Sionna scene loads it. |
| `Geometric_bearing_data/geom_network_<scene>.mat` | Geometric tower network for that scene. A Sionna trial loads it. |
| `Settings/path_settings.json` | Last Path settings popup. The current file is every type on, max depth 5. |
| `Settings/signal_settings.json` | Last Signal settings popup. The current file is 10 MHz at 30 kHz, Case C. |
| `Settings/scene_defaults.json` | One location list per saved Sionna scene |
| `Settings/scene_ground.json` | Ground heights used when a scene places a row |

Rebuilding a scene writes `Autoencoder_Data/enrolled_sionna_<scene>.mat`. A scene other than Empty is also copied onto `enrolled_sionna.mat`. Each scene can have its own tower-network file. Enroll bearing does not train the autoencoder again.

Read from the files on 3 December 2026, `enrolled.mat` is the MATLAB tap, pass line 0.891. The per-scene autoencoders are Etoile 0.427, Munich 0.847, Florence 0.212, San Francisco 0.196, street canyon 0.0414, street canyon with cars 0.0401, Empty 0.880, and floor and wall 0.886. `enrolled_sionna.mat` is that floor-and-wall copy. The geometric files were retrained on 3 December 2026 with 17 rogue towers in each fit: Empty 300 phones, Etoile 275, Munich 289, Florence 79, and San Francisco 230. The 16 November file, pass line 0.202425, is the earlier record in `PROJECT_LOG.md`. The window signal is 10 MHz at 30 kHz, Case C.

## Snapshots

`archive` holds `Backup_2026-11-09`, `Backup_2026-11-14`, `ML_v1_Delay_Bearing`, `Test_v1_No_AI`, `Test_v2_with_AI`, `Test_compare_v1_v2`, and the dated reviews. Run the current check from this folder, not from inside `archive`.
