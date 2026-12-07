# Software flow

jon-bullock. How a call moves through `+towercheck`, from enrollment to a scored row. The trial window calls these same functions. This note follows the functions.

`Theory_of_Operation.md` is the accept rule in more detail. `Beginner_Guide.md` is the window sequence. `Command_Line_Guide.md` is the call syntax.

## One capture

Every enrollment copy and every trial row that is scored goes through the same chain.

```mermaid
flowchart TD
  tx["Carrier from selectData or the enrolled wave"] --> prop["propagate"]
  prop --> mat["MATLAB: one delay, gain 1/distance, four-antenna phase"]
  prop --> sio["Sionna: sionnaPaths, then applyPaths"]
  mat --> noise["addNoise on each antenna at the trial SNR"]
  sio --> noise
  noise --> meas["measureBoth: find PSS and SSS on antenna 1"]
  meas --> ae["networkScore: autoencoder residual"]
  meas --> path["pathScore: tower chance or straight-line path"]
  ae --> row["scoreMeasured writes one log row"]
  path --> row
```

`scoreCapture` is the trial entry to that chain. It checks that a Sionna link is inside the scene, builds the four-antenna recording, and calls `scoreMeasured`. Fixed frame calls `receiveSnapshot`. Random wake-up draws a start sample with `randi`, calls `receiveWake`, and `measureBoth` removes that start so the delay stays the flight time.

`propagate` is the channel split. `"matlab"` is one delay, gain `1 / distance`, and the phase step of the square array. `"sionna"` calls `sionnaPaths` for the session path search, then `applyPaths` sums those rays onto the four antennas. A Sionna link with no arrival stops that capture. In a trial, `scoreCapture` records the row as Not scored and continues. In autoencoder enrollment, a missing observer arrival stops the whole enrollment.

`measureBoth` searches antenna 1 for the PSS and the SSS. The fingerprint is the leftover on those bins after one complex gain is removed. The four antenna-pair sines, the RMS delay, and the first-path share come from the same bins. The autoencoder sees antenna 1 only.

`pathScore` asks whether the locked signal came from the known legitimate tower, even when another radio transmitted. With a geometric network loaded, the score is a chance from 0 to 1 and the branch is `geometric`. The chance passes at or above one half. The early-arrival bound is applied after the chance. With no geometric network, both antenna pairs inside the straight-line window use the straight-line delay and direction, branch `direct`, and the path passes at or below 6. A missing older bearing network still scores that straight line.

`scoreMeasured` accepts the row when the autoencoder is at or below its pass line, the path or chance passes, the early bound passes, and the branch is not `missing`.

## Autoencoder enrollment

`enroll(channel, scene, places)` writes the fingerprint file. An omitted channel stays on the MATLAB tap and writes `Autoencoder_Data/enrolled.mat`. `"sionna"` with a scene writes `Autoencoder_Data/enrolled_sionna_<scene>.mat`. A named scene other than Empty is also copied onto `Autoencoder_Data/enrolled_sionna.mat`.

The steps are:

1. Read the Observer rows and the first Legitimate row. With no table, the observers stay at `[−600, −400]`, `[700, −300]`, and `[−200, 800]`, and the tower stays at `[0, 0]`, all at height 0.
2. On Sionna, ask `sionnaPaths` once per observer. An observer with no arrival stops enrollment before any copy is recorded.
3. Build the enrolled carrier with `makeWaveforms` from the session signal settings. Reset the random stream with `rng(42)`.
4. Record 200 noisy copies at each observer through `receiveSnapshot`, then `measureBoth`. The last 40 copies at each observer are the holdout. The SNR is the enrollment SNR, 20 dB.
5. Scale the 480 training rows by one pattern scale. `trainFingerprintNet` fits the autoencoder for 200 epochs.
6. Set the pass line `gammaV2` at the 99th percentile of the 120 holdout scores. Save that line, the network, the waveforms, the signal, and `rngTrial` in the enrollment file.

A later trial reloads `rngTrial`, so the same trial and the same data choice draw the same noise again.

## Geometric tower network

`enrollGeom(channel, scene, places, sample)` fits the second network. The channel has to be `"sionna"`. The autoencoder file is not rewritten.

It loads `Autoencoder_Data/enrolled_sionna.mat` and uses the carrier stored in that file for the training recordings. For the duration of the call it also forces the path search to every path type on and max depth 5. Both the signal and the path search are put back when the function returns.

The sample counts default to 300 phones and 16 rogue towers. The draw is:

1. Take the first Legitimate row as the expected tower.
2. Draw the street rogues with `drawRogueSites`, seed 97, more than 50 m apart. Every rogue antenna, including the neighbor and the left-out tower, is at the legitimate tower's own antenna height. One extra site, 200 to 400 m out, stays in the fit. One further site is recorded and left out.
3. Draw the phones with `placeOpenPhones`, seed 22, 1.5 m above the street. Roofs are skipped.
4. Record each transmitter, including the left-out tower, with no noise. A phone that hears the legitimate tower and at least one training rogue contributes one yes row per rogue it heard, and the matching no rows.
5. Fit the 16-input network in `enrollGeom` for 100 epochs. The output is the chance the locked signal came from the expected tower.
6. Save `Geometric_bearing_data/geom_network_<scene>.mat`.

`useSceneNetwork` loads that file at the start of a Sionna trial when the tower-network choice matches the scene. A MATLAB trial keeps whatever bearing was stored inside `enrolled.mat`. The current MATLAB file has none, so those trials stay on the straight-line path.

## How a trial starts

Each trial function calls `beginTrial(enrollment, scene, channel)` before the first phone.

1. Load the autoencoder named by `enrollmentFile`. `"matlab"` reads `enrolled.mat`. `"sionna"` with a scene reads `enrolled_sionna_<scene>.mat`. Empty falls back to `enrolled_sionna.mat` when `enrolled_sionna_empty.mat` is missing.
2. If the session signal differs from the signal stored in that file, warn, then build the waveforms from the session signal.
3. Restart the random stream at `rngTrial`.
4. On Sionna, `useSceneNetwork` replaces `S.bearing` with the geometric file when that file is present.

`selectData` then picks the carrier for the rows. `"enrolled"` transmits `S.txLegit` and, for Trial 5, `S.txOther`. `"payload"` builds a second carrier with the same SSB and the same analog radio, and a different PDSCH and PDCCH. Enrollment never loads that second carrier.

The location table, when the trial is given one, supplies the legitimate site, the rogue sites, the phones, and each height. An omitted table uses the open-field sites at height 0.

## What each trial transmits

All of these call `scoreCapture` once per row. The expected tower in `pathScore` is the legitimate site. The transmitter can be a different radio.

| Call | Transmitter | Phones | Repeats |
| --- | --- | --- | --- |
| `trial2` | Legitimate tower | UE rows, or four random phones at height 0 | Three noise draws each |
| `payloadCheck` | Trial 2 on the second carrier | Saved open-field phones | Three |
| `trial3` | Rogue off the line, then Rogue on the line, same waveform | Each UE row, once from each rogue | One |
| `trial4` | Legitimate tower and Rogue off the line, added together | UE rows | One |
| `trial4b` | Those same two transmitters, rogue power stepped down | UE rows | One per power |
| `trial5` | The other analog radio at the legitimate site | UE rows, or four random phones | Three |
| `limitCheck` | Closer rogue, with inserted delay | UE rows on that ray | One |
| `trial1000` | Legitimate tower, then the Rogue off the line row | 1000 drawn phones | One draw each |

`trial2` and `trial5` are the only calls that take a locations menu and a seed. Random locations draws four phones at height 0 and still uses the legitimate sites in the table.

`trial3` copies the selected carrier from each rogue site. A plain UE row is scored from both rogues. The height is the height on that rogue row.

`trial4` adds the two recordings before one noise draw. `trial4b` keeps the same geometry and scales the rogue. `limitCheck` transmits from Closer rogue and inserts delay aimed at the first phone.

`trial1000` draws the phones inside the scene, or inside a 1000 m square on Empty. A city phone is 1.5 m above the street. Each phone is scored once from the legitimate tower and once from the first Rogue off the line row, at that row's east, north, and height. The phone rows and two maps are written to `Results_1000_UE`. The summary counts reached, autoencoder, bearing, and both. The bearing count is the path or chance alone. Both is the full accept, including the early bound.

## Where a call writes

| Call | File |
| --- | --- |
| `enroll("matlab", ...)` | `Autoencoder_Data/enrolled.mat` |
| `enroll("sionna", scene, ...)` | `Autoencoder_Data/enrolled_sionna_<scene>.mat`, and for any scene other than Empty also `enrolled_sionna.mat` |
| `enrollGeom(...)` | `Geometric_bearing_data/geom_network_<scene>.mat` |
| `trial1000(...)` | `Results_1000_UE/<scene>_seed<seed>.csv` and two maps in `Results_1000_UE/maps` |

`signalOptions` and `pathOptions` change the session only. They read and write `Settings/signal_settings.json` and `Settings/path_settings.json` when `loadSignalSettings`, `saveSignalSettings`, `loadPathSettings`, or `savePathSettings` is called. A trial uses the session values. With no session signal, a trial uses the carrier stored in the autoencoder file it loads. The built-in search stays direct path, specular reflection, and diffraction, max depth 2, until a script loads `path_settings.json`.
