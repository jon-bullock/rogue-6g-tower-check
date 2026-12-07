# Command-line guide

jon-bullock. How to run the tower check from the MATLAB Command Window.

Type every command in this guide in the Command Window, with the current folder set to this `Matlab` folder. MATLAB finds the `+towercheck` package only from that folder. `Software_Flow.md` is the path from enrollment to a scored row. `Beginner_Guide.md` is the same first run from the trial window. `GUI_Guide.md` lists every menu. `Theory_of_Operation.md` is the fingerprint, the tower network, and the accept rule.

## What has to be in place

Open MATLAB R2026b and set the current folder to this folder:

```matlab
cd("C:\path\to\Matlab")
```

5G Toolbox supplies `nrWaveformGenerator`, `nrPSS`, and `nrSSS`. Deep Learning Toolbox supplies `trainnet`. Noise is added by a local function, so Communications Toolbox is not required.

A Sionna call starts the Python named in `Setup.md` (Sionna RT 2.2.0). A MATLAB-propagate call does not start it.

The autoencoder files are in `Autoencoder_Data`. The geometric tower networks are in `Geometric_bearing_data`. A trial can load those files. Training again replaces the file that call writes. `Beginner_Guide.md` trains the MATLAB autoencoder, then both San Francisco networks, from the window.

## One session

Settings you set with `signalOptions`, `pathOptions`, and `networkChoice` stay for the rest of this MATLAB session. A new session starts from the built-in signal and the built-in path search. A trial with no session signal uses the carrier stored in the autoencoder file it loads, and keeps that carrier for the rest of the session. Enrollment and a trial print the signal, the file they loaded, and the pass line.

Paste this first when you want the carrier and the ray search last saved from the trial window (`Settings/signal_settings.json` is 3.5 GHz, cell 42, 10 MHz at 30 kHz, Case C; `Settings/path_settings.json` is every path type on, max depth 5):

```matlab
towercheck.signalOptions(towercheck.loadSignalSettings());
towercheck.pathOptions(towercheck.loadPathSettings());
towercheck.networkChoice("reset");
```

Leave those three lines out and enrollment uses the built-in signal (3.5 GHz, cell 42, 10 MHz at 15 kHz, 52 resource blocks, Case A, legitimate offset 150 Hz). A trial then uses the carrier stored in the file it loads. The shipped MATLAB file is 10 MHz at 30 kHz, Case C. The built-in search stays on: direct path, specular reflection, and diffraction, max depth 2. `networkChoice("reset")` scores with `Geometric_bearing_data/geom_network_<scene>.mat` for the scene in the trial call.

To put the session back to those built-in values later:

```matlab
towercheck.signalOptions("reset");
towercheck.pathOptions("reset");
towercheck.networkChoice("reset");
```

A carrier change belongs in the session before you train. A later trial uses the session signal and prints a warning when it differs from the signal stored in the autoencoder file.

```matlab
towercheck.signalOptions(struct("carrierId", "10-30-c", "fcHz", 3.5e9, "nCellID", 42, "ssbPeriodMs", 20));
```

`carrierId` is one of `10-15-a`, `5-15-a`, `20-15-a`, `10-30-c`, `20-30-c`, or `40-30-c`. Frequency is 0.4e9 to 6e9 Hz. Cell ID is 0 to 1007. SSB period is 5, 10, 20, 40, 80, or 160 ms. The legitimate radio fields are `cfoHz`, `ampImbalance`, `phaseImbalanceDeg`, and `nonlinearity`. The Trial 5 radio fields are `otherCfoHz`, `otherAmpImbalance`, `otherPhaseImbalanceDeg`, and `otherNonlinearity`. Omitted fields stay at the built-in radio.

A smaller ray search, for a Sionna trial or a Sionna rebuild:

```matlab
towercheck.pathOptions(struct("los", true, "specularReflection", true, ...
    "diffuseReflection", false, "refraction", false, ...
    "diffraction", true, "edgeDiffraction", false, "maxDepth", 2));
```

`maxDepth` is a whole number from 0 to 5. Enroll bearing sets its own training search (every path type, max depth 5) for that call, then puts this session search back. It does not write `path_settings.json`.

## Scene names

```matlab
[names, labels] = towercheck.sceneCatalog()
```

`names` is the list of scene ids you pass into a call. `labels` is a matching list of display lines. Each line prints that scene's dimensions: the minimum and maximum x, y, and z of its box, in meters. East is x, north is y, and up is z. `labels(1)` is `Empty (no bounding box)` because that scene has no mesh. A later row looks like `Etoile  x [-426.8, 426.8], y [-338.1, 338.1], z [0, 50] m`, and `names` at that same index is `"etoile"`.

The names you pass to a call are `empty`, `floor_wall`, `simple_reflector`, `double_reflector`, `triple_reflector`, `simple_wedge`, `box`, `box_one_screen`, `box_two_screens`, `box_knife`, `simple_street_canyon`, `simple_street_canyon_with_cars`, `etoile`, `munich`, `florence`, and `san_francisco`.

## Train the autoencoder

Enrollment records 200 noisy copies at each observer and writes the autoencoder. The last 40 copies at each observer set the pass line. Run it again when the tower, the observers, or the signal change.

MATLAB tap, three saved observers, tower at `[0, 0]`, height 0. This replaces `Autoencoder_Data/enrolled.mat`:

```matlab
S = towercheck.enroll("matlab", "empty");
```

Sionna, named scene. This writes `Autoencoder_Data/enrolled_sionna_<scene>.mat`. Any scene other than Empty also copies that file to `Autoencoder_Data/enrolled_sionna.mat`. `enrolled.mat` stays in place. With no location table, the observers stay at `[-600, -400]`, `[700, -300]`, and `[-200, 800]`, height 0, and the tower stays at `[0, 0]`, height 0. A Sionna enroll stops if an observer has no arrival.

```matlab
S = towercheck.enroll("sionna", "etoile");
```

Use a saved scene list for the observers and the legitimate tower. That list has to be in `Settings/scene_defaults.json` for the scene.

```matlab
places = towercheck.enrollmentPlaces("san_francisco");
S = towercheck.enroll("sionna", "san_francisco", places);
```

Example 1 is the MATLAB tap on Empty. Example 2 is Sionna on San Francisco, with that scene's saved list.

```matlab
% Example 1
S = towercheck.enroll("matlab", "empty");
% Example 2
places = towercheck.enrollmentPlaces("san_francisco");
S = towercheck.enroll("sionna", "san_francisco", places);
```

| Position | Name | Example 1 | Example 2 | Choices |
| --- | --- | --- | --- | --- |
| 1 | channel | `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |
| 2 | scene | `"empty"` | `"san_francisco"` | A name from `towercheck.sceneCatalog` |
| 3 | places | omitted, so `[]` | `places` | `[]`, or a location table |

`"matlab"` writes `Autoencoder_Data/enrolled.mat`. `"sionna"` writes `Autoencoder_Data/enrolled_sionna_<scene>.mat`, and any scene other than Empty also copies that file to `enrolled_sionna.mat`. An omitted places argument keeps the three saved observers at `[-600, -400]`, `[700, -300]`, and `[-200, 800]`, and the tower at `[0, 0]`, all at height 0. A table uses its Observer rows and its Legitimate row, including each Height cell. The Etoile call above is `"sionna"` with places left off, so it uses those saved sites inside the Etoile mesh.

`S.gammaV2` is the pass line. `S.trainLoss` is the training loss. The Command Window also prints the enrolled position error and the pass line.

## Train the tower network

This call needs Sionna, including `empty`. It draws open-air phones (seed 22, 1.5 m above the street) and street rogues (seed 97), records them with no noise, and writes `Geometric_bearing_data/geom_network_<scene>.mat`. The autoencoder files stay as they are. Pass the sample so the call does not open a dialog.

The UE count is a whole number of at least 5. The rogue count is a whole number of at least 16. Every rogue antenna, including the neighbor and the left-out tower, is at the legitimate tower's own antenna height. One more street site, 200 to 400 m from the tower, stays in the fit. One further rogue is recorded and left out. The defaults used by the window are 300 phones and 16 rogues.

Empty field, tower at `[0, 0]`, height 0, phones in a 1000 m square at 1.5 m:

```matlab
S = towercheck.enrollGeom("sionna", "empty", [], towercheck.geomTrainSample(300, 16));
```

A city scene, with the legitimate tower taken from that scene's saved list:

```matlab
places = towercheck.enrollmentPlaces("florence");
S = towercheck.enrollGeom("sionna", "florence", places, towercheck.geomTrainSample(300, 16));
```

Example 1 is the empty field. Example 2 is Florence with that scene's saved tower.

```matlab
% Example 1
S = towercheck.enrollGeom("sionna", "empty", [], towercheck.geomTrainSample(300, 16));
% Example 2
places = towercheck.enrollmentPlaces("florence");
S = towercheck.enrollGeom("sionna", "florence", places, towercheck.geomTrainSample(300, 16));
```

| Position | Name | Example 1 | Example 2 | Choices |
| --- | --- | --- | --- | --- |
| 1 | channel | `"sionna"` | `"sionna"` | `"sionna"`. A MATLAB channel is rejected. |
| 2 | scene | `"empty"` | `"florence"` | A name from `towercheck.sceneCatalog` |
| 3 | places | `[]` | `places` | `[]`, or a location table with a Legitimate row |
| 4 | sample | `geomTrainSample(300, 16)` | `geomTrainSample(300, 16)` | UE count at least 5. Rogue count at least 16. |

Both examples train 300 phones and 16 street rogues. The first number is the phone count. The second is the number of street masts in the fit. One more site, 200 to 400 m out, stays in the fit. One further rogue is recorded and left out. Omit the sample and the call opens the dialog. `[]` for places puts the tower at `[0, 0]`, height 0. A table's Legitimate height is the antenna height of every drawn rogue, including the neighbor and the left-out tower.

To score a trial with another scene's tower file while the recording still comes from the scene in the trial call:

```matlab
towercheck.networkChoice("etoile");
```

`towercheck.networkChoice("reset")` follows the trial scene again. A missing `geom_network_<scene>.mat` leaves the older straight-line delay and direction in place. The Command Window prints the file it loaded, or says the tower network is missing when you named a file that is not on disk.

## Run a trial

Each trial reloads the autoencoder and restarts the noise at the end of enrollment, so the same call prints the same scores again. The Command Window prints the signal, the file, the pass line, each phone, then one line per capture. A figure shows the links. The call uses the signal and the path search already set in this session.

Arguments are positional. A later argument needs every argument in front of it. Stop early and the rest take the defaults in the table below. Pass `[]` for places when you want the saved open-field sites and still need to set the enrollment argument after it.

Trial 2 and Trial 5 take ten arguments, in this order: locations, seed, data, wake, channel, scene, tower height, phone height, places, enrollment. Trial 3, Trial 4, Trial 4b, and the closer copy take eight: data, wake, channel, scene, tower height, phone height, places, enrollment. Heights are meters. A location table's Height column is the height that gets used.

### Trial 2, legitimate tower

Open field, MATLAB propagate, the four saved phones, enrolled carrier, fixed frame. This loads `enrolled.mat`. The phones are `[200, 400]`, `[0, -400]`, `[150, -250]`, and `[-100, -500]`. The tower is `[0, 0]`. Each phone is scored three times. Leaving every argument off is this same call.

```matlab
[R2, phones] = towercheck.trial2("current", 11, "enrolled", "fixed", "matlab", "empty", 0, 0);
```

`phones` comes back as those four east-north rows. `R2` is the log you pass to `showComparison`.

Random locations, seed 3, still on the open field. The four phones land at `[126, 462]`, `[-264, 166]`, `[639, 744]`, and `[-512, -289]`, height 0, each at least 80 m from `[0, 0]`.

```matlab
[R2, phones] = towercheck.trial2("random", 3, "enrolled", "fixed", "matlab", "empty", 0, 0);
```

Sionna Empty, different data, random wake-up, phones at 1.5 m, Sionna autoencoder. The empty places argument keeps the four saved phones. This loads `enrolled_sionna_empty.mat` when that file exists, and otherwise `enrolled_sionna.mat`.

```matlab
[R2, phones] = towercheck.trial2("current", 11, "payload", "random", "sionna", "empty", 0, 1.5, [], "sionna");
```

Example 1 is the random-locations call. Example 2 is the Sionna Empty call. Trial 5 uses the same ten positions. Example 1 leaves off places and enrollment, so those two stay `[]` and `"matlab"`.

```matlab
% Example 1
[R2, phones] = towercheck.trial2("random", 3, "enrolled", "fixed", "matlab", "empty", 0, 0);
% Example 2
[R2, phones] = towercheck.trial2("current", 11, "payload", "random", "sionna", "empty", 0, 1.5, [], "sionna");
```

| Position | Name | Example 1 | Example 2 | Choices |
| --- | --- | --- | --- | --- |
| 1 | locations | `"random"` | `"current"` | `"current"` or `"random"` |
| 2 | seed | `3` | `11` | Any whole number. Used when locations is `"random"`. |
| 3 | data | `"enrolled"` | `"payload"` | `"enrolled"` or `"payload"` |
| 4 | wake | `"fixed"` | `"random"` | `"fixed"` or `"random"` |
| 5 | channel | `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |
| 6 | scene | `"empty"` | `"empty"` | A name from `towercheck.sceneCatalog` |
| 7 | tower height | `0` | `0` | Meters, zero or greater. Used when places is omitted. |
| 8 | phone height | `0` | `1.5` | Meters, zero or greater. Used when places is omitted, and for a random draw. |
| 9 | places | omitted, so `[]` | `[]` | `[]`, or a location table |
| 10 | enrollment | omitted, so `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |

**Locations.** `"current"` uses the four saved phones when places is empty: `[200, 400]`, `[0, -400]`, `[150, -250]`, and `[-100, -500]`. A location table uses that table's UE rows. `"random"` draws four new phones from the seed, at the phone height, each at least 80 m from the legitimate tower. The tower in the table stays where it is. Example 1 draws the seed-3 phones. Example 2 scores the four saved phones.

**Seed.** The window's list is 11, 2, 3, 5, 1401 (Empty, 1000 phones), 1501 (Etoile), 1601 (Munich), 1701 (Florence), and 1801 (San Francisco). Any other whole number is accepted. Seed 11 is the default. Example 1 uses 3, and that seed places the four phones. Example 2 passes 11 while locations is `"current"`, so the seed is unused.

**Data.** `"enrolled"` transmits the carrier the models were fit on. `"payload"` keeps that SSB and that trial's analog radio, and replaces the PDSCH and PDCCH (RNTI 61, NID 311, PN23, 16QAM on the PDSCH). Example 1 uses the enrolled carrier. Example 2 uses the second carrier, so the fingerprint sees the same PSS and SSS with different data around them.

**Wake.** `"fixed"` starts the recording at subframe 0, which is how enrollment was recorded. `"random"` starts at a sample inside the repeating waveform. The search finds the PSS, that start is removed, and the scored delay stays the flight time. Example 1 is a fixed frame. Example 2 is a random start.

**Channel.** `"matlab"` is one delay, gain `1 / distance`, and the phase step of the square array. It does not use the scene mesh. `"sionna"` builds the recording from the session path search. A script that never loads `path_settings.json` keeps direct path, specular reflection, and diffraction, max depth 2. Example 1 is the MATLAB tap. Example 2 starts Sionna.

**Scene.** The name selects the Sionna mesh and, with enrollment `"sionna"`, the autoencoder file. MATLAB propagate ignores the mesh. The names are `empty`, `floor_wall`, `simple_reflector`, `double_reflector`, `triple_reflector`, `simple_wedge`, `box`, `box_one_screen`, `box_two_screens`, `box_knife`, `simple_street_canyon`, `simple_street_canyon_with_cars`, `etoile`, `munich`, `florence`, and `san_francisco`. Both examples use `empty`, which has no mesh. On Sionna that is an open volume.

**Tower height and phone height.** Meters above the ground. `0` keeps the ground-level link. A location table's Height column replaces both numbers. Example 1 puts the tower and the phones on the ground. Example 2 keeps the tower on the ground and lifts each saved phone to 1.5 m.

**Places.** `[]` keeps the saved open-field sites for this trial. A table can hold `Observer`, `UE`, `Legitimate`, `Rogue off the line`, `Rogue on the line`, `Closer rogue`, `UE off the line`, and `UE on the line`. Trial 2 scores the Legitimate row and the UE rows. Example 1 omits this argument, which is the same as `[]`. Example 2 passes `[]` so the enrollment argument can follow it.

**Enrollment.** `"matlab"` reads `enrolled.mat`. `"sionna"` reads `enrolled_sionna_<scene>.mat`. For Empty, a missing `enrolled_sionna_empty.mat` falls back to `enrolled_sionna.mat`. Example 1 omits this argument and loads `enrolled.mat`. Example 2 loads the Sionna Empty autoencoder.

Florence, with the location list saved for that scene. Height comes from the table, so the `0, 0` in the call is unused. `"sionna"` at the end reads `enrolled_sionna_florence.mat`.

```matlab
[observers, rogues, phones, found] = towercheck.loadSceneDefaults("florence");
places = [observers; rogues; phones];
[R2, ue] = towercheck.trial2("current", 11, "enrolled", "fixed", "sionna", "florence", 0, 0, places, "sionna");
```

`found` is false when that scene has no saved list. The saved lists are `florence`, `etoile`, `munich`, `san_francisco`, `simple_street_canyon`, and `simple_street_canyon_with_cars`. On the saved street-canyon list, Rogue off the line is about `[50.06, 22.26]`, height 22.3 m. Trial 2 scores the legitimate row and the UE rows.

### Trial 5, other radio

Same phones, same three noise draws, and the same ten positions as Trial 2. The transmitter is the other analog radio at the legitimate site. Run this after the open-field Trial 2 and the two logs share the four phones.

Example 1 is the open field. Example 2 is Florence with the list loaded for Trial 2.

```matlab
% Example 1
[R5, phones] = towercheck.trial5("current", 11, "enrolled", "fixed", "matlab", "empty", 0, 0);
% Example 2
[R5, ue] = towercheck.trial5("current", 11, "enrolled", "fixed", "sionna", "florence", 0, 0, places, "sionna");
```

| Position | Name | Example 1 | Example 2 | Choices |
| --- | --- | --- | --- | --- |
| 1 | locations | `"current"` | `"current"` | `"current"` or `"random"` |
| 2 | seed | `11` | `11` | Any whole number. Used when locations is `"random"`. |
| 3 | data | `"enrolled"` | `"enrolled"` | `"enrolled"` or `"payload"` |
| 4 | wake | `"fixed"` | `"fixed"` | `"fixed"` or `"random"` |
| 5 | channel | `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |
| 6 | scene | `"empty"` | `"florence"` | A name from `towercheck.sceneCatalog` |
| 7 | tower height | `0` | `0` | Meters, zero or greater. Used when places is omitted. |
| 8 | phone height | `0` | `0` | Meters, zero or greater. Used when places is omitted, and for a random draw. |
| 9 | places | omitted, so `[]` | `places` | `[]`, or a location table |
| 10 | enrollment | omitted, so `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |

The choices mean the same as in the Trial 2 table. Example 1 scores the four saved phones from the other radio at `[0, 0]` and loads `enrolled.mat`. Example 2 uses the Florence UE rows and the Florence Legitimate row, and loads `enrolled_sionna_florence.mat`. The `0, 0` heights are unused once `places` has a Height column.

### Trial 3, copied waveform

The legitimate waveform is copied from a rogue site. The score still points at the legitimate site. This call has no locations argument and no seed. The eight positions are the Trial 2 list starting at data.

Example 1 is the open field. With no table, one phone list starts off the line at `[-200, -400]` and one starts on the line at `[0, -400]`. The off-line rogue is `[700, 300]` and the on-line rogue is `[0, 500]`, both at the tower height in the call. Example 2 is Munich, different data, random wake-up, with that scene's saved list.

```matlab
% Example 1
R3 = towercheck.trial3("enrolled", "fixed", "matlab", "empty", 0, 0);
% Example 2
[observers, rogues, phones, found] = towercheck.loadSceneDefaults("munich");
places = [observers; rogues; phones];
R3 = towercheck.trial3("payload", "random", "sionna", "munich", 0, 0, places, "sionna");
```

| Position | Name | Example 1 | Example 2 | Choices |
| --- | --- | --- | --- | --- |
| 1 | data | `"enrolled"` | `"payload"` | `"enrolled"` or `"payload"` |
| 2 | wake | `"fixed"` | `"random"` | `"fixed"` or `"random"` |
| 3 | channel | `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |
| 4 | scene | `"empty"` | `"munich"` | A name from `towercheck.sceneCatalog` |
| 5 | tower height | `0` | `0` | Meters, zero or greater. Used when places is omitted. |
| 6 | phone height | `0` | `0` | Meters, zero or greater. Used when places is omitted. |
| 7 | places | omitted, so `[]` | `places` | `[]`, or a location table |
| 8 | enrollment | omitted, so `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |

The choices mean the same as in the Trial 2 table. Example 1 loads `enrolled.mat`. Example 2 loads `enrolled_sionna_munich.mat`, and the Height column replaces the two zeros. A street-canyon copy uses the same eight positions with `"enrolled"`, `"fixed"`, `"sionna"`, `"simple_street_canyon"`, that scene's `places`, and `"sionna"`. Its off-line rogue is about `[50.06, 22.26]`, height 22.3 m.

### Trial 4, both transmitters

The legitimate tower and the rogue off the line transmit together. The eight positions match Trial 3.

Example 1 is the open field. With no table the phones are `[0, -80]` and `[700, 220]`, and the rogue is `[700, 300]`. Example 2 is Etoile with that scene's saved list.

```matlab
% Example 1
R4 = towercheck.trial4("enrolled", "fixed", "matlab", "empty", 0, 0);
% Example 2
[observers, rogues, phones, found] = towercheck.loadSceneDefaults("etoile");
places = [observers; rogues; phones];
R4 = towercheck.trial4("enrolled", "fixed", "sionna", "etoile", 0, 0, places, "sionna");
```

| Position | Name | Example 1 | Example 2 | Choices |
| --- | --- | --- | --- | --- |
| 1 | data | `"enrolled"` | `"enrolled"` | `"enrolled"` or `"payload"` |
| 2 | wake | `"fixed"` | `"fixed"` | `"fixed"` or `"random"` |
| 3 | channel | `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |
| 4 | scene | `"empty"` | `"etoile"` | A name from `towercheck.sceneCatalog` |
| 5 | tower height | `0` | `0` | Meters, zero or greater. Used when places is omitted. |
| 6 | phone height | `0` | `0` | Meters, zero or greater. Used when places is omitted. |
| 7 | places | omitted, so `[]` | `places` | `[]`, or a location table |
| 8 | enrollment | omitted, so `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |

The choices mean the same as in the Trial 2 table. Example 1 loads `enrolled.mat`. Example 2 loads `enrolled_sionna_etoile.mat` and transmits from the Legitimate row and the Rogue off the line row in `places`. The two zeros are unused once that table has a Height column.

### Trial 4b, adversary turned down

The same two transmitters, and the same eight positions as Trial 4. The rogue is scaled through 1, 0.7, 0.5, 0.3, 0.2, 0.1, 0.05, and 0.03. The scale and the rogue site are chosen for the first phone and reused.

Example 1 is the open field. With no table the first phone is `[0, -80]`, then the four saved phones, and the rogue is `[700, 300]`. Example 2 is San Francisco, different data, fixed frame.

```matlab
% Example 1
R4b = towercheck.trial4b("enrolled", "fixed", "matlab", "empty", 0, 0);
% Example 2
[observers, rogues, phones, found] = towercheck.loadSceneDefaults("san_francisco");
places = [observers; rogues; phones];
R4b = towercheck.trial4b("payload", "fixed", "sionna", "san_francisco", 0, 0, places, "sionna");
```

| Position | Name | Example 1 | Example 2 | Choices |
| --- | --- | --- | --- | --- |
| 1 | data | `"enrolled"` | `"payload"` | `"enrolled"` or `"payload"` |
| 2 | wake | `"fixed"` | `"fixed"` | `"fixed"` or `"random"` |
| 3 | channel | `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |
| 4 | scene | `"empty"` | `"san_francisco"` | A name from `towercheck.sceneCatalog` |
| 5 | tower height | `0` | `0` | Meters, zero or greater. Used when places is omitted. |
| 6 | phone height | `0` | `0` | Meters, zero or greater. Used when places is omitted. |
| 7 | places | omitted, so `[]` | `places` | `[]`, or a location table |
| 8 | enrollment | omitted, so `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |

The choices mean the same as in the Trial 2 table. Example 1 loads `enrolled.mat`. Example 2 loads `enrolled_sionna_san_francisco.mat` and scales the Rogue off the line row in `places`. The two zeros are unused once that table has a Height column.

### Closer copy

A rogue on the same ray inserts delay aimed at the first phone. The eight positions match Trial 3.

Example 1 is the open field. With no table the first phone is `[0, -400]` and the closer rogue is `[0, -200]`. Example 2 is Etoile, fixed frame, enrolled carrier.

```matlab
% Example 1
Rlim = towercheck.limitCheck("enrolled", "fixed", "matlab", "empty", 0, 0);
% Example 2
[observers, rogues, phones, found] = towercheck.loadSceneDefaults("etoile");
places = [observers; rogues; phones];
Rlim = towercheck.limitCheck("enrolled", "fixed", "sionna", "etoile", 0, 0, places, "sionna");
```

| Position | Name | Example 1 | Example 2 | Choices |
| --- | --- | --- | --- | --- |
| 1 | data | `"enrolled"` | `"enrolled"` | `"enrolled"` or `"payload"` |
| 2 | wake | `"fixed"` | `"fixed"` | `"fixed"` or `"random"` |
| 3 | channel | `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |
| 4 | scene | `"empty"` | `"etoile"` | A name from `towercheck.sceneCatalog` |
| 5 | tower height | `0` | `0` | Meters, zero or greater. Used when places is omitted. |
| 6 | phone height | `0` | `0` | Meters, zero or greater. Used when places is omitted. |
| 7 | places | omitted, so `[]` | `places` | `[]`, or a location table |
| 8 | enrollment | omitted, so `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |

The choices mean the same as in the Trial 2 table. Example 1 loads `enrolled.mat`. Example 2 loads `enrolled_sionna_etoile.mat` and inserts the delay from the Closer rogue row toward the first phone. The two zeros are unused once `places` has a Height column.

### Different data on the MATLAB autoencoder

`payloadCheck` is Trial 2 on the second carrier. It always loads `enrolled.mat` and always transmits `"payload"`. It has no data argument, no places argument, and no enrollment argument. For a Sionna autoencoder with different data, call `trial2` with `"payload"` and `"sionna"`, as in Example 2 under Trial 2.

Example 1 is the four saved phones, fixed frame, MATLAB tap. Example 2 draws four phones from seed 3, starts at a random sample, and runs the Sionna path search on Empty. Both still load `enrolled.mat`.

```matlab
% Example 1
[Rpay, phones] = towercheck.payloadCheck("current", 11, "fixed", "matlab", "empty", 0, 0);
% Example 2
[Rpay, phones] = towercheck.payloadCheck("random", 3, "random", "sionna", "empty", 0, 1.5);
```

| Position | Name | Example 1 | Example 2 | Choices |
| --- | --- | --- | --- | --- |
| 1 | locations | `"current"` | `"random"` | `"current"` or `"random"` |
| 2 | seed | `11` | `3` | Any whole number. Used when locations is `"random"`. |
| 3 | wake | `"fixed"` | `"random"` | `"fixed"` or `"random"` |
| 4 | channel | `"matlab"` | `"sionna"` | `"matlab"` or `"sionna"` |
| 5 | scene | `"empty"` | `"empty"` | A name from `towercheck.sceneCatalog` |
| 6 | tower height | `0` | `0` | Meters, zero or greater. |
| 7 | phone height | `0` | `1.5` | Meters, zero or greater. |

The choices mean the same as in the Trial 2 table. Example 1 scores `[200, 400]`, `[0, -400]`, `[150, -250]`, and `[-100, -500]` at height 0. Example 2 draws the seed-3 phones and lifts them to 1.5 m. Seed 11 in Example 1 is unused because locations is `"current"`.

Collect the structs you have and print the table. A green or red cell is a window feature. The Command Window prints the check name and a count of accepted rows.

```matlab
R = towercheck.emptyLog();
R = [R, R2, R3, R5];
resultTable = towercheck.showComparison(R)
```

## Arguments

Words are lowercase strings. Heights are meters. An omitted argument uses the default in this table.

| Argument | Trial 2 and Trial 5 | Trial 3, Trial 4, Trial 4b, closer copy | Meaning |
| --- | --- | --- | --- |
| locations | 1st, default `"current"` | — | `"current"` uses the saved phones, or the UE rows when `places` is passed. `"random"` draws four phones from the seed at `phoneHeight`. |
| seed | 2nd, default `11` | — | Used when locations is `"random"`. Menu values are 11, 2, 3, 5, 1401 (Empty, 1000 phones), 1501 (Etoile), 1601 (Munich), 1701 (Florence), and 1801 (San Francisco). Any other whole number is accepted. |
| data | 3rd, default `"enrolled"` | 1st, default `"enrolled"` | `"enrolled"` is the carrier stored with the models. `"payload"` keeps the SSB and the analog radio and changes the PDSCH and PDCCH. |
| wake | 4th, default `"fixed"` | 2nd, default `"fixed"` | `"fixed"` starts at subframe 0. `"random"` starts at a sample inside the repeating waveform. The scored delay stays the flight time. |
| channel | 5th, default `"matlab"` | 3rd, default `"matlab"` | `"matlab"` is one delay and one gain. `"sionna"` uses the session path search. |
| scene | 6th, default `"empty"` | 4th, default `"empty"` | A name from `towercheck.sceneCatalog`. MATLAB propagate ignores the mesh. |
| towerHeight | 7th, default `0` | 5th, default `0` | Meters. Used when `places` is omitted. A table uses the Height column of each transmitter row. |
| phoneHeight | 8th, default `0` | 6th, default `0` | Meters. Used when `places` is omitted, and for a random draw. A table uses each UE row's Height. |
| places | 9th, default `[]` | 7th, default `[]` | Location table. Empty keeps the saved sites for that trial. |
| enrollment | 10th, default `"matlab"` | 8th, default `"matlab"` | `"matlab"` reads `enrolled.mat`. `"sionna"` reads `enrolled_sionna_<scene>.mat`. |

What each trial transmits:

- **Trial 2**, `trial2`. The legitimate tower. Each phone is scored three times.
- **Trial 3**, `trial3`. The legitimate waveform copied from a rogue site. The score is toward the legitimate site.
- **Trial 4**, `trial4`. The legitimate tower and the rogue off the line, added together.
- **Trial 4b**, `trial4b`. The same two transmitters, with the rogue scaled down. The scale is chosen for the first phone and reused.
- **Trial 5**, `trial5`. The other analog radio at the legitimate site.
- **Closer copy**, `limitCheck`. A rogue on the same ray inserts delay aimed at the first phone.

With no location table, Trial 3 uses one list off the line starting at `[-200, -400]` and one list on the line starting at `[0, -400]`. Trial 4 uses `[0, -80]` and `[700, 220]`. Trial 4b starts at `[0, -80]`, then the four saved phones, with the rogue at `[700, 300]`. The closer copy starts at `[0, -400]`, then the extra phones, then `[0, -80]` and `[0, -600]`. The Command Window prints the coordinates before the scores.

## A location table

Build a table when you want sites other than the saved open-field lists. Roles are `Observer`, `UE`, `Legitimate`, `Rogue off the line`, `Rogue on the line`, `Closer rogue`, `UE off the line`, and `UE on the line`. East, north, and height are meters.

```matlab
role = ["Legitimate"; "UE"; "UE"; "UE"; "UE"; "Rogue off the line"];
east = [0; 200; 0; 150; -100; 700];
north = [0; 400; -400; -250; -500; 300];
up = [40; 1.5; 1.5; 1.5; 1.5; 40];
places = table(role, east, north, up, VariableNames=["Role", "East", "North", "Height"]);
places = towercheck.normalizePlaces(places);
```

Pass `places` into the trial. Trial 3 scores `UE off the line` against `Rogue off the line`, and `UE on the line` against `Rogue on the line`. Trial 4, Trial 4b, and the 1000-phone call read `Rogue off the line`. The closer copy reads `Closer rogue`.

`towercheck.defaultPlaces("t2")` is the open-field Trial 2 list (`"t5"`, `"t3"`, `"t4"`, `"t4b"`, and `"lim"` are the other lists). Those tables have no rogue rows. Add a rogue row before Trial 3, Trial 4, Trial 4b, the closer copy, or the 1000-phone call.

A scene list already saved from the window:

```matlab
[observers, rogues, phones, found] = towercheck.loadSceneDefaults("san_francisco");
places = [observers; rogues; phones];
```

## One thousand phones

`trial1000` needs a location table with a `Legitimate` row and a `Rogue off the line` row. It draws `phoneCount` phones (default 1000) from the seed, scores each phone once from the legitimate tower and once from that rogue row, and asks both times whether the signal came from the legitimate tower. A city phone is 1.5 m above the street. Empty is a 1000 m square centered on the tower, every phone at 1.5 m.

Example 1 is Etoile, seed 1501, the Etoile entry on the window's seed menu. Example 2 is Empty, seed 1401. San Francisco uses seed 1801, Florence 1701, and Munich 1601. The same call with another scene name and that scene's seed writes a separate CSV.

```matlab
% Example 1
[observers, rogues, phones, found] = towercheck.loadSceneDefaults("etoile");
places = [observers; rogues; phones];
summary = towercheck.trial1000(1501, "enrolled", "fixed", "sionna", "etoile", places, "sionna", 1000)
% Example 2
role = ["Legitimate"; "Rogue off the line"];
east = [0; 700];
north = [0; 300];
up = [40; 40];
places = table(role, east, north, up, VariableNames=["Role", "East", "North", "Height"]);
places = towercheck.normalizePlaces(places);
summary = towercheck.trial1000(1401, "enrolled", "fixed", "sionna", "empty", places, "sionna", 1000)
```

| Position | Name | Example 1 | Example 2 | Choices |
| --- | --- | --- | --- | --- |
| 1 | seed | `1501` | `1401` | Any whole number. This seed places the phones. |
| 2 | data | `"enrolled"` | `"enrolled"` | `"enrolled"` or `"payload"` |
| 3 | wake | `"fixed"` | `"fixed"` | `"fixed"` or `"random"` |
| 4 | channel | `"sionna"` | `"sionna"` | `"matlab"` or `"sionna"` |
| 5 | scene | `"etoile"` | `"empty"` | A name from `towercheck.sceneCatalog` |
| 6 | places | `places` | `places` | A table with a Legitimate row and a Rogue off the line row |
| 7 | enrollment | `"sionna"` | `"sionna"` | `"matlab"` or `"sionna"` |
| 8 | phone count | `1000` | `1000` | A whole number of at least 1. Omitted means 1000. |

Data, wake, channel, scene, and enrollment mean the same as in the Trial 2 table. There is no locations argument and no height argument. Example 1 takes the tower and the off-line rogue from the Etoile list and draws 1000 phones 1.5 m above the street. Example 2 puts the tower at `[0, 0]`, height 40 m, and the off-line rogue at `[700, 300]`, height 40 m, then draws 1000 phones in the 1000 m square at 1.5 m. Both scores ask whether the signal came from the legitimate tower.

The phone rows go to `Results_1000_UE/<scene>_seed<seed>.csv`. Two maps go to `Results_1000_UE/maps`, one file ending in `_legitimate.png` and one ending in `_rogue.png`. The same scene and seed replace that CSV and those maps. `summary` is a table of reached, autoencoder, bearing, and both, with one row for each transmitter.

## How to read a line

With a geometric tower network the line is:

`Autoencoder 0.190, tower chance 0.996, geometric, Accepted`

The autoencoder passes at or below the pass line printed for that file. The tower chance passes at or above one half. Accepted means the autoencoder, the tower chance, and the early-arrival bound all passed. Path failed means the chance is below one half.

With no geometric network the line uses the older path score, which passes at or below 6:

`Autoencoder 0.469, path 0.005, direct, Accepted`

`direct` on that score line means both antenna pairs sat inside the straight-line window. `network` means the older bearing network supplied the delay and the sines. `Bearing network missing` means no geometric network was loaded and the phone was outside that window. A missing arrival is `Not scored`, and the rest of the trial still runs.

`showComparison` prints `Accepted on N of M rows` under the table.

## Files a command writes

| Call | File |
| --- | --- |
| `enroll("matlab", ...)` | `Autoencoder_Data/enrolled.mat` |
| `enroll("sionna", scene, ...)` | `Autoencoder_Data/enrolled_sionna_<scene>.mat`, and for any scene other than Empty also `enrolled_sionna.mat` |
| `enrollGeom(...)` | `Geometric_bearing_data/geom_network_<scene>.mat` |
| `trial1000(...)` | `Results_1000_UE/<scene>_seed<seed>.csv` and two maps in `Results_1000_UE/maps` |

`signalOptions` and `pathOptions` change this session only. They do not write `signal_settings.json` or `path_settings.json`. A trial reads those files only after you pass them in with `loadSignalSettings` and `loadPathSettings`. With no session signal, the trial uses the carrier already stored in the autoencoder file.

## The long script

`Test_autoencoder.m` is the same calls, with the open-field defaults filled in: MATLAB propagate, Empty, enrolled carrier, fixed frame, and `"matlab"` enrollment. From this folder:

```matlab
run("Test_autoencoder.m")
```

That run trains `enrolled.mat` again, then runs Trial 2, the payload check, Trial 3, Trial 5, Trial 4, Trial 4b, and the closer copy, and prints one results table. To change a choice, edit the variable above that call in the script, or paste the function call from this guide instead of running the whole file.
