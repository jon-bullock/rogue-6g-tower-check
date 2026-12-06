# Beginner guide

jon-bullock. A first run of the trial window: build the autoencoder, build the geometric tower network, then run Trial 2 and Trial 3. Part 1 is the open field on MATLAB propagate. Part 2 is San Francisco on Sionna.

`Setup.md` installs Sionna. `GUI_Guide.md` lists every menu. `Command_Line_Guide.md` is the same work from the Command Window.

## Before you start

Open MATLAB R2026b. In the Command Window, set the current folder to this `Matlab` folder and open the window:

```matlab
cd("C:\path\to\Matlab")
openTrialGui
```

`openTrialGui` closes an old trial window and loads the files on disk. After a change to these files, close the old window and run `openTrialGui` again. `Test_autoencoder.m` and `Test_autoencoder_Live_Script.mlx` call the same functions. The live script needs the Live Editor. Regenerating that live script clears the menus stored in the file.

The window has three columns. The left column chooses the trial and starts a run. The middle column is the location table. The right column is the log, with the results table under it.

Two networks are trained from this window.

- **Rebuild autoencoder** records the legitimate tower at the Observer rows and trains the fingerprint. MATLAB propagate writes `Autoencoder_Data/enrolled.mat`. A Sionna scene writes `Autoencoder_Data/enrolled_sionna_<scene>.mat`.
- **Enroll bearing** trains the geometric tower network. It needs Channel set to Sionna. It writes `Geometric_bearing_data/geom_network_<scene>.mat` and leaves the autoencoder file in place.

A MATLAB trial uses the autoencoder and the straight-line path. A Sionna trial uses the autoencoder and the geometric tower network. The phone accepts when the autoencoder passes, the path or tower chance passes, and the locked delay is not more than one sample early.

The folders already contain trained files. The steps below train them again, so each button replaces the file it writes. San Francisco training searches the city mesh and then trains for many epochs. Leave the progress popup open until the status line says the file is saved.

For this first pass, set **Data** to **Enrolled data** and **Wake-up** to **Fixed frame**. The window opens on Different data and Random wake-up. Enrolled data is the carrier the models are fit on. Fixed frame starts at subframe 0, which is how enrollment is recorded.

Leave **Save scene defaults** alone. That button replaces the saved location list for the scene on screen.

## Part 1. MATLAB propagate

Channel stays on **MATLAB propagate**. Enrollment stays on **MATLAB enrollment**. Scene, Tower network, Open scene, and Path settings stay off. Sionna is not started.

### 1. Read the open-field table

The table opens with these rows. East, north, and height are meters. Height is 0.

| Label | Role | East | North |
| --- | --- | ---: | ---: |
| Observer 1 | Observer | −600 | −400 |
| Observer 2 | Observer | 700 | −300 |
| Observer 3 | Observer | −200 | 800 |
| Legitimate | Legitimate | 0 | 0 |
| Rogue off the line | Rogue off the line | 700 | 300 |
| Rogue on the line | Rogue on the line | 0 | 500 |
| Closer rogue | Closer rogue | 0 | −200 |
| UE1 | UE | 200 | 400 |
| UE2 | UE | 0 | −400 |
| UE3 | UE | 150 | −250 |
| UE4 | UE | −100 | −500 |

Show can be checked or clear. A trial still scores every row. Open scene is the button that uses Show, and it is off for MATLAB propagate.

### 2. Set the first trial

1. Trial: **Legitimate tower, phone moves (Trial 2)**.
2. Data: **Enrolled data**.
3. Wake-up: **Fixed frame**.
4. Channel: **MATLAB propagate**.
5. Enrollment: **MATLAB enrollment**.
6. Locations: **Table locations**.
7. Seed: **11**. Locations and Seed are enabled for Trial 2. Table locations uses the four UE rows. The seed is used when Locations is Random locations.

### 3. Build the MATLAB autoencoder

Press **Rebuild autoencoder**. The confirm window says this replaces `Autoencoder_Data/enrolled.mat`. Press **Rebuild**. Cancel leaves the file as it is.

The progress popup and the status line follow the recording, the training, and the save. MATLAB has three steps. The training line changes when the epoch number changes. When it finishes, the log prints the pass line and the status line names that pass line. The Sionna autoencoder files stay in place. Enroll bearing stays unused on this channel. The status line asks for Sionna if that button is pressed here.

### 4. Run Trial 2

Press **Run this trial**.

The legitimate tower at `[0, 0]` transmits to each UE row, three times. The log names `enrolled.mat`, the MATLAB tap, and the pass line. The tower network line says the tower network is missing, and the path score is the straight-line delay and direction. The results table has twelve rows, three for each phone. A row is Accepted when the autoencoder and the path both pass. Green is a pass. Red is a fail.

### 5. Run Trial 3

1. Trial: **Copied waveform at another site (Trial 3)**.
2. Leave Data, Wake-up, Channel, Enrollment, and the location table as they are. Locations and Seed turn off. The four UE rows stay in the table.

Press **Run this trial**.

Trial 3 transmits the enrolled waveform from a rogue site. Each UE row is scored once from **Rogue off the line** at `[700, 300]` and once from **Rogue on the line** at `[0, 500]`. Both scores still use the legitimate tower at `[0, 0]`. The log prints the off-line copy first, then the on-line copy. Two link maps open beside the window. The results table holds those score rows. A copy at the wrong place fails when the path, or a later tower chance, does not pass.

## Part 2. San Francisco on Sionna

This part needs the Sionna environment in `Setup.md` (Sionna RT 2.2.0). MATLAB starts that Python. It does not use `pyenv`.

### 6. Choose the scene

1. Channel: **Sionna**. Enrollment switches to **Sionna enrollment** with it. Scene, Tower network, Open scene, Path settings, and Save scene defaults turn on.
2. Scene: the row that starts with **San Francisco**. Its box is about x [−508.2, 713.5], y [−468, 459.7], z [0, 170.6] m.
3. Tower network: **Selected scene**.

Choosing San Francisco loads the saved location list. The table becomes:

| Role | East | North | Height |
| --- | ---: | ---: | ---: |
| Observer | −119.431 | −88.521 | 45 |
| Observer | 700 | −300 | 55.245 |
| Observer | −119.431 | 417.493 | 20 |
| Rogue off the line | 400 | 200 | 70 |
| Rogue on the line | 0 | 350 | 55 |
| Closer rogue | 0 | −200 | 55 |
| Legitimate | 0 | 0 | 40 |
| UE | 200 | 400 | 7.412 |
| UE | 0 | −400 | 60.530 |
| UE | 155.675 | −248.052 | 31.767 |
| UE | −99.502 | −468.004 | 89.980 |

The legitimate tower is `[0, 0]`, height 40 m. Rogue off the line is 30 m above that tower. Some Show boxes are clear. Enrollment still uses every Observer row, and a trial still scores every UE row.

**Open scene** draws the checked rows in the browser. It is optional. **Path settings** is already every path type on and max depth 5. **Signal settings** is already 3.5 GHz, cell 42, 10 MHz at 30 kHz, Case C. Leave both as they are for this walkthrough.

### 7. Build the San Francisco autoencoder

Press **Rebuild autoencoder**.

Press **This scene**. That trains San Francisco and writes `Autoencoder_Data/enrolled_sionna_san_francisco.mat`. The same file is also copied to `Autoencoder_Data/enrolled_sionna.mat`. `enrolled.mat` stays in place.

**Choose scenes** is the other button. It trains each scene whose box is checked, and the saved scenes start checked. This walkthrough uses **This scene** so only San Francisco is trained.

Sionna enrollment has four steps: confirm each observer hears the tower, record 200 copies at each observer, train the autoencoder, and save. The progress line looks like `San Francisco. Step 2 of 4. Observer 1 of 3, copy 20 of 200.` Wait until the status line says the autoencoder is saved and the log prints the pass line.

### 8. Build the San Francisco tower network

Press **Enroll bearing**.

The dialog asks for two counts. Leave **UE count** at 300 and **Rogue towers** at 16. Press **OK**. Cancel leaves every file unchanged.

The fit draws 300 phones 1.5 m above the San Francisco street, skipping roofs, and 16 rogue towers on the street, plus one left out. One more street site, 200 to 400 m from the tower, stays in the fit. Every rogue antenna, including that neighbor and the left-out tower, is at the legitimate tower's own antenna height. The recordings are noiseless. The location table stays as it is. The file is `Geometric_bearing_data/geom_network_san_francisco.mat`. The autoencoder file is left in place.

The progress line names the phone placement, each recorded tower, and the training step. When it finishes, the status line names San Francisco and the number of phones that entered the fit. San Francisco then appears in the Tower network menu. Leave that menu on **Selected scene**.

### 9. Run Trial 2 on San Francisco

1. Trial: **Legitimate tower, phone moves (Trial 2)**.
2. Data: **Enrolled data**.
3. Wake-up: **Fixed frame**.
4. Channel: **Sionna**.
5. Enrollment: **Sionna enrollment**.
6. Scene: **San Francisco**.
7. Tower network: **Selected scene**.
8. Locations: **Table locations**.
9. Seed: **11**.

Press **Run this trial**.

The legitimate tower at `[0, 0]`, height 40 m, transmits to the four UE rows, three times each. The log names `enrolled_sionna_san_francisco.mat`, the pass line, and `geom_network_san_francisco.mat`. The path column is the tower chance. The branch name is `geometric`. A row is accepted when the autoencoder passes, the chance is at or above one half, and the locked delay is not more than one sample early. The results table has twelve rows.

### 10. Run Trial 3 on San Francisco

1. Trial: **Copied waveform at another site (Trial 3)**.
2. Leave Data, Wake-up, Channel, Enrollment, Scene, Tower network, and the location table as they are.

Press **Run this trial**.

Each of the four UE rows is scored once from **Rogue off the line** at `[400, 200]`, height 70 m, and once from **Rogue on the line** at `[0, 350]`, height 55 m. Both scores use the legitimate tower at `[0, 0]`, height 40 m. The log names the same autoencoder file and the same tower network as Trial 2. The copy should fail the tower chance when the waveform did not come from that legitimate site.

## How to read the results table

The log prints one line per capture. The table repeats that score.

| Column | What it holds |
| --- | --- |
| Autoencoder | Residual score. It passes at or below the pass line printed above the table. |
| Path | Straight-line path score on the MATLAB run. Tower chance on the San Francisco run. |
| Check | Accepted, Path failed, Autoencoder failed, Autoencoder and path failed, Early arrival, Bearing network missing, or Not scored. |

Not scored means that phone had no arrival. Early arrival means the locked delay is more than one sample earlier than the straight line to the legitimate tower.

## What the other trials do

The same location table is used for every trial. Changing the trial does not move the rows.

- **Trial 4** scores each UE from the legitimate tower and from Rogue off the line. Both scores use the legitimate tower.
- **Trial 4b** uses those two transmitters and turns the rogue power down.
- **Trial 5** puts the other analog radio at the legitimate site and scores each UE three times. Locations and Seed turn on again.
- **Closer copy** transmits from Closer rogue and inserts delay. On San Francisco that row is `[0, −200]`, height 55 m.
- **1000 UE Test** draws 1000 phones from the Seed menu. For San Francisco the listed seed is **1801**. Each phone is scored once from the legitimate tower and once from Rogue off the line. The rows and two maps are written to `Results_1000_UE`. That run is much longer than Trial 2.

After Trial 2 and Trial 3, Different data and Random wake-up can be turned on from the same two menus. Different data keeps the SSB and changes the PDSCH and PDCCH. Random wake-up gives each phone its own start sample.
