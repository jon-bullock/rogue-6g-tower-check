# Equipment

jon-bullock. The radios in the current simulation: one legitimate tower, three observers, the phones, and the rogue transmitters. `Beginner_Guide.md` uses the open-field table for the MATLAB run and the saved San Francisco list for the Sionna run.

East is x and north is y, in meters. Height is meters above the ground. On an open-field run every height starts at 0. On a Sionna scene, a row with no surface under it is moved inside the mesh, and its height becomes that surface plus 0.5 m. MATLAB propagate restores the open-field east, north, and height 0.

The phone knows its own position and its heading. Broadside faces north.

## Legitimate tower

The Legitimate row is the tower the phone is deciding whether to trust. On the open field it sits at `[0, 0]`, height 0. On the saved Etoile list the first Legitimate row is `[-130, 20]`, height 49 m, which is the tower stored in `geom_network_etoile.mat`. On the saved San Francisco list the first Legitimate row is `[0, 0]`, height 40 m, which is the tower stored in `geom_network_san_francisco.mat`.

Rebuild autoencoder transmits from the Legitimate row, including its height. On MATLAB propagate that row is the one in the table, and an empty table still uses `[0, 0]` at height 0. On Sionna, the selected scene uses the Legitimate row in the table. Another chosen scene uses its saved Legitimate row, or the open-field tower when that scene has no saved list. The autoencoder is the residual of that transmission after each observer removes its own channel.

Enroll bearing uses the first Legitimate row as the expected tower. The training phones and the rogue towers are drawn around that site, inside the selected scene. The tower chance at trial time points at this same row, including when another radio transmitted the waveform.

Trial 2 and Trial 5 transmit from this row. Trial 3, Trial 4, Trial 4b, and the closer copy still predict the path toward it while another radio is also on the air.

The built-in analog radio on this tower is a 150 Hz frequency offset, amplitude imbalance 0.04, phase imbalance 3 degrees, and nonlinearity 0.02. Signal settings can change that radio. The carrier is the enrolled 5G downlink unless the trial is set to Different data.

More than one Legitimate row can sit in the table. Trials that pair sites walk those rows. The first Legitimate row is the one enrollment transmits from, and it is the tower named in the straight-line check and in the tower-network geometry.

## Observers

Three observers enroll the tower. They have known positions and a common time. Each records the legitimate transmission, and the enrollment removes that observer's channel before the autoencoder is fit. The phone later uses the stored model. The observers do not have to be online for a trial.

The open-field triangle, height 0, is:

| Label | East | North |
| --- | ---: | ---: |
| Observer 1 | −600 | −400 |
| Observer 2 | 700 | −300 |
| Observer 3 | −200 | 800 |

The tower at `[0, 0]` sits inside that triangle. The time-difference position stored in the file is fit from these three delays. On the open-field enrollment that fit is about 3.7 m from the true tower. The path check uses the Legitimate row, so that few meters stay in the file as `modelPos` and do not move the straight line or the tower-network geometry.

Observer rows are shared by every trial. East, north, and height can be edited. **Add observer** adds a row. Enrollment needs at least three observers. A Sionna rebuild stops, and does not replace the file, if an observer has no arrival from the Legitimate row.

Each observer record used by the autoencoder is a noisy capture at 20 dB SNR, 200 copies. Enroll bearing does not use the observers. It draws its own phones.

## Phones (UEs)

A UE row is a handset the trials score. The open-field Trial 2 and Trial 5 phones are:

| Label | East | North |
| --- | ---: | ---: |
| UE1 | 200 | 400 |
| UE2 | 0 | −400 |
| UE3 | 150 | −250 |
| UE4 | −100 | −500 |

Each of those phones is scored three times, with a new noise draw each time. Random locations, seeds 11, 2, 3, and 5, replaces those four phones and leaves the towers in the table. The drawn phones stay at height 0.

The handset has four antennas:

- Antenna 1 at the phone position. This is the fingerprint antenna.
- Antenna 2 half a wavelength east.
- Antenna 3 half a wavelength north.
- Antenna 4 at the far corner.

At the built-in 3.5 GHz the side of the square is about 4.3 cm. The phone's heading is known, so east and north on the square match east and north on the map. The fingerprint does not use antennas 2, 3, or 4. The tower chance and the older path score use all four.

**Add UE** adds a phone at the origin until you type east and north. UE labels follow the order of the UE rows. Hiding a row in the Show column changes the 3D view and leaves the score list the same. A trial scores every UE row.

On a Sionna scene the saved location list, if you have stored one, replaces these open-field phones for every trial. `Settings/scene_defaults.json` holds lists for the street canyon, the street canyon with cars, Etoile, Munich, Florence, and San Francisco. The street-canyon list puts the legitimate site at `[0, 0]`, height about 0.47 m. UE2 on that list is at height 51.44 m, which is above the scene box.

## Phones used to train the tower network

Enroll bearing draws a separate set of phones. They are uniform across the selected scene's bounding box, with seed 22, and each one sits 1.5 m above the street. The location table is not that draw. A column is a street or a hillside when the downward ray meets one surface. A column is a roof when the next surface is more than 2.5 m lower, and that column is skipped. A candidate is kept when both of these are true:

- An upward ray from the phone hits nothing.
- At least one of eight horizontal directions, capped at 80 m, reaches 20 m. A hit on upward-facing ground is the hillside and does not count as a wall.

The dialog sets how many of those phones to keep. The default is 300. The same scene, count, and seed redraw the same phones. On Etoile the street is at 0 m, so the phones are at 1.5 m. On the Etoile retrain saved on 16 November 2026, before this street rule, 276 of the drawn phones entered the fit. A San Francisco check of 8 phones, seed 22, placed them from 10.0 m to 65.8 m. The San Francisco tower file saved on 19 November 2026 drew 300 phones and kept 230 in the fit.

## Rogue transmitters in the location table

Three rogue roles share the table. They transmit a copy of a waveform or, in Trial 5's case, the table is unused because Trial 5 uses the other radio at the legitimate site.

| Role | Open-field site | East and north | Height |
| --- | --- | --- | --- |
| Rogue off the line | `[700, 300]` | Editable. | Editable. The trial transmits from the typed height. |
| Rogue on the line | `[0, 500]` | An edit is put back. On a Sionna scene the row can keep the site that scene already assigned. | Editable. East and north stay put. |
| Closer rogue | `[0, −200]` | Same rule as the rogue on the line. | Editable. Same rule. |

Rogue off the line is the copied waveform beside the legitimate tower. Trial 3 uses it for the off-line phones. Trial 4 and Trial 4b use it as the second transmitter. East and north are the numbers you type. On the open field the row starts at `[700, 300]`. On the saved street-canyon list it is about `[50.06, 22.26]`, height 22.3 m, and Trial 3 transmits the copy from that site.

Rogue on the line sits due north of the open-field tower. Trial 3 uses it for the phones on that ray. The direction matches the legitimate tower, so the path has to catch it by the delay or by the tower chance. Type 25 in its Height cell and that copy is transmitted from 25 m. East and north stay at the site already in the row.

Closer rogue sits due south of the tower, between the tower and a phone farther south. The closer-copy trial inserts 200 m of delay aimed at the first phone. A phone on that same outward ray can still accept, because the inserted delay fills the gap and the direction still matches.

The rogue copies the carrier selected for that trial, enrolled data or different data, through the legitimate analog radio. It does not use the Trial 5 radio. Trial 5's other radio stays at the legitimate site.

## Rogue towers used to train the tower network

Enroll bearing draws its own rogue sites. They are uniform on the street inside the selected scene box, seed 97. Roof columns are skipped. Each site is more than 50 m from the legitimate tower and from the other drawn sites. Every rogue antenna, including the neighbor and the left-out tower, is at the first Legitimate row's own antenna height. One more street site, 200 to 400 m from the tower, stays in the fit. The dialog count, at least 16 and 16 by default, is the number of street towers that enter the fit. The same-height neighbor enters the fit as well. One more site is recorded and left out. These sites are separate from the three rogue rows in the location table. The Etoile file saved on 16 November 2026 used 16 training rogues and one left-out tower, from the earlier draw that held every rogue at the legitimate tower's absolute height. The San Francisco file saved on 19 November 2026 also used 16 training rogues. Its left-out tower is at height 70.5 m, the local street plus that 24.5 m mast. The Munich, Florence, and San Francisco files a trial loads now are the 5 December networks in `Geometric_bearing_data`. Every rogue antenna in those files is at the legitimate tower height. The Etoile file was written again at 10:28 by the window enrollment. Empty remains the 3 December network.

## What each trial connects

| Trial | Who transmits | Who is scored | Path points at |
| --- | --- | --- | --- |
| 2 | Legitimate row | UE rows, 3 repeats | That same legitimate site |
| 3 | Rogue off the line, and rogue on the line | Phones off the line, then phones on the line | Legitimate site |
| 4 | Legitimate and rogue off the line together | UE rows | Legitimate site |
| 4b | Same pair, rogue power stepped down | UE rows, at each scale | Legitimate site |
| 5 | Other radio at the legitimate site | UE rows, 3 repeats | That legitimate site |
| Closer copy | Closer rogue, with inserted delay | Phones along the ray | Legitimate site |
| 1000 UE Test | Legitimate tower, then the Rogue off the line row at its table height | 1000 drawn phones, once each | Legitimate site |

Heights on a transmitter and a phone both enter the slant range. The geometric network takes the phone height, the tower height, the locked delay, the four sines, and the two channel summaries. The fingerprint does not take height as an input. Height changes the residual only because it changes the paths in the recording.
