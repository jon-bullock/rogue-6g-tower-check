# GUI guide

jon-bullock. The trial window opened by `openTrialGui`. `Beginner_Guide.md` is the first-run sequence: train the MATLAB autoencoder and run Trial 2 and Trial 3, then train both San Francisco networks and run those same two trials.

The window has three columns. The left column is the trial and the run buttons. The middle column is the location table, with Save scene defaults and Path settings under that table. The right column is the log, with the results table under it.

Run it from the `Matlab` folder:

```matlab
openTrialGui
```

Close an old window and run that again after the code changes. The open window keeps the functions it already loaded.

## Left column

**Trial.** Trial 2, Trial 3, Trial 4, Trial 4b, Trial 5, the closer copy, and 1000 UE Test. One location table is shared. Changing the trial does not move the phones, the towers, or the observers. The note above the location buttons follows the selected trial. Selecting 1000 UE Test fills the seed with the recorded draw for the scene in the Scene menu: 1401 for Empty, 1501 for Etoile, 1601 for Munich, 1701 for Florence, and 1801 for San Francisco. Changing the scene while that trial stays selected switches the seed the same way. Another scene keeps the number already in the box. The test draws 1000 phones from that seed. A city phone is 1.5 m above the street, a roof is skipped, and a hillside keeps its own ground, so San Francisco follows the terrain. The empty scene draws a 1000 m square centered on the legitimate tower, with every phone at 1.5 m. Each phone is scored once from that tower and once from the Rogue off the line row, at the east, north, and height in the table. Both scores use the legitimate tower. The table shows reached, autoencoder, bearing, and both. The phone rows are written to `Results_1000_UE`. Two maps, one for each transmitter, are written to `Results_1000_UE/maps`. A phone is colored no path, neither, autoencoder only, bearing only, both, or early bound. The same scene and seed replace that CSV and those two maps. The recorded run used Enrolled data and Fixed frame.

**Data.** Enrolled data or Different data. The window opens on Different data. Enrolled data is the carrier stored with the models. Different data keeps the SSB and the analog radio and changes the PDSCH and PDCCH. Every trial has this menu.

**Wake-up.** Fixed frame or Random wake-up. The window opens on Random wake-up, which starts somewhere inside the repeating waveform. Fixed frame starts at subframe 0. The scored delay uses flight time after the recording start is removed. Enrollment stays on the fixed frame.

**Channel.** MATLAB propagate or Sionna. MATLAB propagate is one delay and one gain. Sionna uses the path types in Path settings.

**Enrollment.** This menu chooses MATLAB or Sionna. MATLAB enrollment reads `Autoencoder_Data/enrolled.mat`. A named Sionna scene reads `Autoencoder_Data/enrolled_sionna_<scene>.mat`. Empty reads `enrolled_sionna_empty.mat` when that file exists, and otherwise `enrolled_sionna.mat`. Rebuild writes those files. Enroll bearing leaves them in place.

**Scene.** Enabled when Channel is Sionna. Empty has no mesh. The other names are the scenes shipped with Sionna RT, each followed by its minimum and maximum x, y, and z in meters. Choosing a scene loads the location list saved for it, when one exists. Otherwise rows that fall outside the mesh are moved inside, and height becomes the surface plus 0.5 m. The scene builds the recording.

**Tower network.** Enabled when Channel is Sionna. The default is Selected scene, which loads `Geometric_bearing_data/geom_network_<scene>.mat` for the scene in the Scene menu. The other entries are saved tower networks, labeled by scene. Choosing one scores the trial with that file while the Scene menu still builds the recording. A scene with no saved file leaves the tower network missing. On Empty, that missing file keeps the straight-line delay and direction. After Enroll bearing finishes, the new scene appears in this menu.

**Locations and Seed.** Locations is enabled for Trial 2 and Trial 5. Seed is also enabled for 1000 UE Test, and selecting that trial fills the recorded seed for the current scene. Table locations uses the UE rows. Random locations draws four phones at height 0. The seed list is 11, 2, 3, 5, 1401 (Empty scene, 1000 UE test), 1501 (Etoile, 1000 UE test), 1601 (Munich, 1000 UE test), 1701 (Florence, 1000 UE test), and 1801 (San Francisco, 1000 UE test). Choosing a row fills the number box. The number box also accepts another whole number. The towers in the table stay put.

**Path settings.** This button sits under the location table. It is enabled for Sionna. The popup is explained under Path settings below. A trial, a rebuild, and Open scene use this search. Enroll bearing uses a separate training search and then restores this one.

**Signal settings.** The popup is explained under Signal settings below. Sionna uses the carrier frequency, and the phone's antenna spacing follows it. OK saves `Settings/signal_settings.json`. A rebuild stores those settings in the enrollment file. A later trial uses the window's signal and warns when it differs from the file.

**Open scene.** Draws the checked rows in the browser. Each radio keeps its table name and its own color. A trial still scores every row, including a row whose Show box is clear.

**Save scene defaults.** This button sits under the location table, beside Path settings. It stores the current location list for the selected Sionna scene in `Settings/scene_defaults.json`. Choosing that scene again uses the list for every trial. The button is off for the empty scene and for MATLAB propagate.

**Run this trial.** Scores the selected trial and fills the log and the results table. On Sionna, the tower network is the file named by the Tower network menu. A progress popup stays open for that trial. Its text and bar follow the phone being scored. The 1000 UE test names each batch of phones, first from the legitimate tower and then from the rogue.

**Rebuild autoencoder.** Records 200 noisy copies at each Observer row and trains the autoencoder. MATLAB propagate uses the Legitimate row in the table and replaces `enrolled.mat`. On Sionna, the first choice trains the scene selected in the Scene menu, including Empty and a toy scene. **Choose scenes** lists every scene as a checkbox. The saved scenes start checked, and the scene on screen stays checked. A click checks or clears that scene only. It trains the scenes that are still checked. The scene on screen uses the table. Another scene uses its saved observers and legitimate tower, or the open-field observers moved inside that mesh when nothing is saved. The file is `enrolled_sionna_<scene>.mat`. `enrolled.mat` stays in place. A Sionna trial loads the file for the scene in the Scene menu. Empty uses `enrolled_sionna_empty.mat` after that scene has been trained, and otherwise the unsuffixed `enrolled_sionna.mat`. The progress line names the scene, the scene count when more than one is training, and the step inside that scene, such as Step 2 of 4. This button does not train the tower network. `geom_network_<scene>.mat` stays.

**Enroll bearing.** Requires Channel Sionna. Empty is allowed. The dialog asks for the UE count and the rogue-tower count. The defaults are 300 and 16. Cancel leaves every file unchanged. On a city, OK draws that many phones 1.5 m above the street, skipping roofs, and that many rogue towers on the street, plus one left-out tower. Every rogue antenna, including the neighbor and the left-out tower, is at the legitimate tower's own antenna height. One more street site, 200 to 400 m from the tower, stays in the fit. Hillsides stay. On Empty, the phones are drawn in a 1000 m square centered on the legitimate tower, at 1.5 m, and the rogue towers sit in that square at the tower height, more than 50 m apart, including that same 200 to 400 m neighbor. It records noiseless waves and saves `Geometric_bearing_data/geom_network_<scene>.mat`. A Sionna trial on that scene loads the file. The status line then names the scene and the number of phones that entered the fit. The autoencoder stays as it was. The UE count has to be a whole number of at least 5. The rogue count has to be a whole number of at least 16.

While a run, a rebuild, or a bearing enrollment is in progress, the run buttons and the menus are disabled. Run this trial, Rebuild autoencoder, and Enroll bearing each open a progress popup on this window. Its text and bar follow the current step. A trial names the phone it is scoring. The autoencoder sentence changes when the epoch number changes. The tower-network sentence names the open-air placement, each recorded tower, and the training rows. The status line under the buttons shows the same sentence. The popup closes when that run finishes or stops.

## Path settings

Path settings is the Sionna search for a trial, a rebuild, and Open scene. MATLAB propagate ignores it. The button is under the location table and turns on when Channel is Sionna. The popup title is "Sionna paths." OK keeps the search and writes `Settings/path_settings.json`. Closing the trial window writes that file too. Cancel leaves the search you already had. The next time the window opens, it reads the file.

Each box asks Sionna for one kind of ray. Max depth is the most interactions one ray may contain. A direct path has zero interactions. A single wall bounce has one. The spinner is a whole number from 0 to 5.

| Control | What it asks for | How the log names it |
| --- | --- | --- |
| Direct path | Line of sight | `direct path`, then the length in meters |
| Specular reflection | Mirror bounce off a surface | `Wall bounces` |
| Diffuse reflection | Scattered bounce off a surface | `Wall bounces` |
| Refraction | A ray through a surface | `Refraction` |
| Diffraction | A bend at a corner or wedge | `Corner bend` |
| Edge diffraction | A bend at an edge | `Corner bend` |
| Max depth | Most interactions on one ray, 0 to 5 | `max depth` on the path-search line |

Specular and diffuse both print as wall bounces. Diffraction and edge diffraction both print as a corner bend. A checked type still needs room in Max depth. With Max depth at 0, the bounce and bend boxes add no rays, because those rays have at least one interaction. With every box clear, the log says every path type is off and the link is Not scored.

The trial log starts the Sionna section with one sentence. `Settings/path_settings.json` prints:

`Sionna paths: direct on, specular on, diffuse on, refraction on, diffraction on, edge diffraction on, max depth 5.`

A script that never opens the window, and never loads that file, keeps the built-in search: direct path, specular reflection, and diffraction on, the other three off, max depth 2.

Enroll bearing, while it is recording training phones, uses every path type and max depth 5. That search lives only for the training run. The saved file stays at the depth you last pressed OK on.

**Example, the saved search.** Channel Sionna, leave Path settings as saved: every box checked, Max depth 5. Run Trial 2. The first Sionna line names that depth-5 search. The phone's recording is the sum of the rays that search returns.

**Example, a smaller search.** Open Path settings. Clear Diffuse reflection and Refraction. Press OK. The next trial's first Sionna line reads `diffuse off, refraction off`. The phone then hears the direct path, specular wall bounces, corner diffraction, and edge diffraction, with at most five interactions on a ray. Press Cancel instead of OK and the previous search stays.

## Signal settings

Signal settings builds the waveform. The popup title is "Signal settings." OK writes `Settings/signal_settings.json`. Cancel leaves the previous signal. The carrier menu keeps bandwidth, subcarrier spacing, resource blocks, and SSB case together on the row you pick.

| Field | You can set | Saved in Settings | Built-in, if the file is missing |
| --- | --- | --- | --- |
| Carrier | 5 MHz / 15 kHz / 25 RB / Case A; 10 MHz / 15 kHz / 52 RB / Case A; 20 MHz / 15 kHz / 106 RB / Case A; 10 MHz / 30 kHz / 24 RB / Case C; 20 MHz / 30 kHz / 51 RB / Case C; 40 MHz / 30 kHz / 106 RB / Case C | 10 MHz, 30 kHz, 24 RB, Case C | 10 MHz, 15 kHz, 52 RB, Case A |
| Frequency | 0.4 to 6 GHz | 3.5 GHz | 3.5 GHz |
| Cell ID | 0 to 1007 | 42 | 42 |
| SSB period | 5, 10, 20, 40, 80, or 160 ms | 20 ms | 20 ms |
| Legitimate offset | −5000 to 5000 Hz | 150 Hz | 150 Hz |
| Legitimate amplitude imbalance | 0 to 0.5 | 0.04 | 0.04 |
| Legitimate phase imbalance | −45 to 45 degrees | 3 degrees | 3 degrees |
| Legitimate nonlinearity | 0 to 0.5 | 0.02 | 0.02 |
| Other-radio offset | −5000 to 5000 Hz | −400 Hz | −400 Hz |
| Other-radio amplitude imbalance | 0 to 0.5 | 0.15 | 0.15 |
| Other-radio phase imbalance | −45 to 45 degrees | −8 degrees | −8 degrees |
| Other-radio nonlinearity | 0 to 0.5 | 0.08 | 0.08 |

The legitimate radio is the tower in Trial 2, Trial 3, Trial 4, Trial 4b, and the closer copy. The other radio is the transmitter in Trial 5. Sionna sets the scene frequency from the frequency field, and the half-wavelength square follows it. At 3.5 GHz the side of the square is about 4.3 cm.

**Example, the saved carrier.** Leave the popup as saved and run any Sionna trial. The log opens with `Signal: 3.500 GHz, cell 42, offset 150 Hz, 10 MHz at 30 kHz, Case C, period 20 ms.` A named Sionna scene loads its own autoencoder. The unsuffixed file on disk is floor and wall, pass line 0.886. The pass lines read from the files on 3 December 2026 are in `PROJECT_LOG.md`.

**Example, a carrier change.** Open Signal settings. Choose `10 MHz, 15 kHz, 52 RB, Case A`. Leave frequency at 3.5 GHz and cell ID at 42. Set the legitimate offset to 200 Hz. Press OK. The next log line is `Signal: 3.500 GHz, cell 42, offset 200 Hz, 10 MHz at 15 kHz, Case A, period 20 ms.` The autoencoder still holds the residual it was trained on, so press Rebuild autoencoder on the channel you want before you treat the pass line as the new radio.

## Other values, with the numbers filled in

**Data.** Enrolled data sends the carrier stored with the models. Different data, which is how the window opens, keeps the SSB and the analog radio and changes the PDSCH and PDCCH. On Trial 2 the log says `Data: different PDSCH and PDCCH, same SSB` and `Waveform rms difference 1.380`. Enrollment never records that second carrier.

**Wake-up.** Fixed frame starts at subframe 0, which is how enrollment is recorded. Random wake-up, the window default, starts at a sample inside the repeating waveform. A street-canyon row printed `recording start 608830`. The search finds the PSS, that start is removed, and the scored delay stays the flight time.

**Tower network.** Selected scene, the window value, follows the Scene menu. Choose Etoile while Scene is Munich and the recording is Munich while the score uses `geom_network_etoile.mat`. Choose Selected scene on a scene that has no file and the log says the tower network is missing.

**Locations and Seed.** Table locations scores the UE rows. Random locations, on Trial 2 and Trial 5, draws four phones at height 0 and leaves the towers where they are. Seed 11 is the window value. Seed 3 places UE1 at `[126, 462]`, UE2 at `[−264, 166]`, UE3 at `[639, 744]`, and UE4 at `[−512, −289]`. Choosing one of those rows fills the number box. The number box also accepts another whole number.

**Location table.** East and north are meters, and you can type them for an observer, a UE, a legitimate tower, and Rogue off the line. On the open field, change UE1 from `[200, 400]` to east 250 and the next Trial 2 scores `[250, 400]` at the height already in the cell. Rogue on the line stays at `[0, 500]` on the open field, and Closer rogue stays at `[0, −200]`. Type 25 in the Height cell of Rogue on the line and Trial 3 transmits that copy from 25 m. On the saved street-canyon list, Rogue off the line is at about `[50.06, 22.26]`, height 22.3 m, and Trial 3 copies the waveform from there. Height is meters on every rogue row. Street-canyon UE2 is stored at height 51.44 m, which is above that scene's box, and the log says so before it scores the row. Clear Show on UE4 and Open scene omits UE4. Run this trial still scores UE4.

**Enroll bearing.** The dialog fields are UE count `300` and Rogue towers `16`. Count is a whole number of at least 5. Rogue towers is a whole number of at least 16. Phones are 1.5 m above the street, seed 22. Rogues use seed 97. Every rogue antenna, including the neighbor and the left-out tower, is at the legitimate tower's own antenna height. One more street site, 200 to 400 m from the tower, stays in the fit. On Etoile the street is at 0 m, so count 300 and seed 22 redraw the same phones at 1.5 m. On a hill the same rule puts the phone 1.5 m above that slope and skips roofs. Cancel leaves the scene file and the enrollment files unchanged.

## Location table

The columns are Label, Role, East (m), North (m), Height (m), and Show.

Label is assigned from the role and the row order. UE1 is the first UE row. Observer 1 is the first observer. A single tower of a role keeps that role's name. The label cell is not edited.

Role can be Observer, UE, Legitimate, Rogue off the line, Rogue on the line, Closer rogue, or UE off the line and UE on the line where a trial uses those names. Changing a row to Rogue on the line or Closer rogue locks it to that role's site.

East and north are editable for observers, UEs, legitimate towers, and Rogue off the line. Rogue on the line stays at `[0, 500]` on the open field, and Closer rogue stays at `[0, −200]`. Editing those two puts the coordinates back, and the status line says so. On a Sionna scene those two can keep the site the scene already gave them.

Height is meters, and it can be typed on every rogue row as well as on an observer, a UE, and a legitimate tower. On the open field it stays at the typed value. Type 25 on Rogue on the line and Trial 3 transmits that copy from 25 m, while east and north stay at `[0, 500]`. The same cell on Closer rogue and on Rogue off the line is used by the closer copy and by Trials 3, 4, and 4b. A height below zero is put back. After a Sionna scene has placed a row, editing east or north keeps the height already in the cell.

Show chooses what Open scene draws. Every row starts checked. Clearing Show leaves that radio out of the 3D view. The trial still scores it.

**Add UE** adds a phone. **Add transmitter** adds a Legitimate row. **Add observer** adds an Observer row. **Remove** deletes the selected row. Rogue on the line and Closer rogue are put back if you remove them. A new row on a Sionna scene is placed on the surface when the scene has one.

MATLAB propagate restores the open-field east, north, and height 0 when you leave a scene. A row you added or removed while a scene was selected stays with that scene's saved list once you press Save scene defaults.

The UE rows are the phones a trial scores. Enroll bearing draws its own phones 1.5 m above the street and does not read those rows. It does read the first Legitimate row. Every drawn rogue antenna, including the neighbor and the left-out tower, uses that row's own antenna height. One more site, 200 to 400 m out, stays in the fit.

## Right column

The log is the text of the run. It names the signal, the enrollment file, the autoencoder pass line, the tower-network file, and that network's trained scene and tower. On Sionna it names the scene box, the path search, and each phone. For each phone it says whether the point is inside the box and lists the direct path, the wall bounces, the corner bend, and refraction, with lengths in meters.

Each scored capture is one line. With a geometric network the line is autoencoder score, tower chance, branch `geometric`, and the check. A random wake-up also prints the recording start. With the older score the line is autoencoder score, path score, and branch `direct`, `network`, or `missing`.

The results table repeats those rows. The path column holds the tower chance when the branch is `geometric`, and the older path score otherwise.

| Cell | Green | Red |
| --- | --- | --- |
| Autoencoder | Score at or below the pass line | Score over the pass line |
| Path | Tower chance at or above one half, or older path score at or below 6 | Path failed, or the bearing network is missing |
| Check | Accepted | Any other check |

The words in the cells are black. A missing arrival is Not scored and stays uncolored. When the bearing network is missing and the autoencoder is also over its line, the check says "Bearing network missing and autoencoder failed," and both the autoencoder cell and the path cell are red. An early arrival with both scores inside their lines leaves those two cells green and turns the Check cell red.

Accepted on N of M rows is printed in the log under the captures.
