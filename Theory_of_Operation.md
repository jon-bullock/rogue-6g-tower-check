# Theory of operation

jon-bullock. How the current phone check decides to accept a tower. `Software_Flow.md` is how a call moves from enrollment to a scored row. `Beginner_Guide.md` is how to train the two networks and run Trial 2 and Trial 3 from the window.

Three observers with known positions watch one legitimate tower and each remove their own channel. An autoencoder is fit to the transmitter residual that remains. A second fit, on a separate set of phones, learns the chance that a locked arrival came from that same tower. The deployed record is the autoencoder plus that geometric tower network. The phone later compares a new capture with the stored record. The phone does not train. The observers do not have to stay online.

A capture is accepted only when the fingerprint passes, the tower chance passes, and the locked delay is not more than one sample earlier than the straight line to the known legitimate tower. When no geometric network is loaded, the older four-baseline path score takes the place of the chance.

## The waveform

The transmitter is a 5G NR downlink carrier from `nrDLCarrierConfig` and `nrWaveformGenerator`. The built-in row is FR1, cell 42, 3.5 GHz, 10 MHz, 15 kHz, 52 resource blocks, SSB Case A, period 20 ms. The signal saved for the window is 10 MHz at 30 kHz, 24 resource blocks, Case C, still at 3.5 GHz, cell 42, and period 20 ms. One sample at 15.36 MHz is 19.52 m. At 30 kHz the sample rate follows that carrier. The PSS is NID2 = 0. The SSS uses NID1 = 14. The phone searches for that PSS and the SSS two symbols later. PBCH stays out of the fingerprint.

The legitimate radio paints a small analog error on the ideal wave: 150 Hz offset, amplitude imbalance 0.04, phase imbalance 3 degrees, and a cubic term of 0.02. The other radio, used by Trial 5, is −400 Hz, 0.15, −8 degrees, and 0.08. Different data keeps the SSB and that radio and changes the PDSCH and PDCCH. The PSS and SSS sequences match. The full waveform does not.

The 6G Exploration Library is installed. This check does not call it. There is no separate 6G synchronization signal in this simulation. The 5G SSB is the signal the phone already knows how to find.

## The fingerprint

Antenna 1 is the only antenna in the autoencoder. The phone finds the PSS and SSS, takes the 127 PSS bins and the 127 SSS bins, and removes one complex gain. The input is those bins as real and imaginary parts, 508 numbers. One scale is used for every bin, and the mean leftover is left in the numbers.

The network is 508, 64, 16, 64, 508, with a ReLU after each hidden layer. Training uses Adam on the mean squared error for 200 epochs, mini-batches of 32, learning rate 0.001, and an L2 penalty of 0.0001. Noise of standard deviation 0.2 is added to the input. The target is the clean row. The phone only calls `predict`.

Enrollment records 200 noisy copies at each observer, at 20 dB SNR. The first 160 copies at each observer, 480 rows, train the network. The last 40 at each observer, 120 rows, set the pass line at the 99th percentile of their scores. The score is the mean squared error between the scaled leftover and the network output. A capture passes at or below that line. The line is stored in the enrollment file, and every trial prints it. The 11 November open-field print was 0.602. Earlier on 16 November 2026 `enrolled_sionna.mat` printed pass line 0.36 on scene etoile, and the file on disk that day was San Francisco, pass line 0.202425. The files a trial loads now are in `Autoencoder_Data`. `enrolled.mat` is the MATLAB tap, pass line 0.891. A named Sionna scene loads `enrolled_sionna_<scene>.mat`. Empty loads `enrolled_sionna_empty.mat`, pass line 0.880. The unsuffixed `enrolled_sionna.mat` is floor and wall, pass line 0.886, the last scene other than Empty copied there. Etoile is 0.427, Munich 0.847, Florence 0.212, and San Francisco 0.196. A rebuild writes the file for that scene and prints the new line.

The autoencoder does not estimate bearing. A copied waveform can match this residual and still be rejected by the tower chance, and a wave from the right place with a different radio can fail this residual while the chance passes.

## The four baselines

The phone is a square. Antenna 1 is at the handset. Antenna 2 is half a wavelength east. Antenna 3 is half a wavelength north. Antenna 4 is at the far corner, half a wavelength east and half a wavelength north. At 3.5 GHz that side is about 4.3 cm. Changing the carrier frequency in Signal settings changes the spacing and the frequency sent to Sionna. Delay in seconds is distance over the speed of light and does not depend on that frequency.

Each baseline reports a sine from the carrier phase of the sum of the far antenna times the conjugate of the near antenna. The two east baselines are antennas 1–2 and 3–4. The two north baselines are antennas 1–3 and 2–4. On a half-wavelength baseline, sine +1 and sine −1 are the same voltage, so a later comparison uses the phase gap. A phone due south of the tower can measure north as −1 or as +1 and still match the straight line.

These four sines are inputs to the geometric tower network. They are also the measurements in the older path score, which is used when no geometric network is loaded.

## The geometric tower network

The network returns one number, from 0 to 1: the chance the locked signal came from the expected tower. The expected tower is the known legitimate site the phone is checking, including when a rogue transmitted the waveform. The chance passes at or above one half.

The input is 16 numbers, saved with the model in this order:

1. East of the phone minus east of the expected tower.
2. North of the phone minus north of the expected tower.
3. Height of the phone minus height of the expected tower.
4. Slant distance between those two points.
5. Locked delay, in seconds.
6. Excess of that delay over the slant, `tau − distance / c`.
7. East sine, antennas 1–2.
8. East sine, antennas 3–4.
9. North sine, antennas 1–3.
10. North sine, antennas 2–4.
11. Sine of azimuth from the phone toward the expected tower.
12. Cosine of that azimuth.
13. Sine of elevation from the phone toward the expected tower.
14. Cosine of that elevation.
15. RMS delay spread of the PSS and SSS channel, in seconds.
16. First-path power divided by the total power of that channel.

When the horizontal distance is under 1 m, the azimuth sine is 0 and the cosine is 1. When the slant is under 1 m, the elevation sine is 0 and the cosine is 1. The channel summary rebuilds the complex gains on the bins where the known PSS or SSS is present, averages the two where both exist, and takes an IFFT. The first path is the earliest tap at or above 5 percent of the peak. If that tap sits in the second half, the power is rotated so the tap is first. The RMS is measured from that tap, using taps at or above 5 percent of the peak. The first-path ratio is that tap's power over the total power.

Before the network, each input is z-scored with the mean and standard deviation saved in the file. The layers are a 16-input layer with no extra normalization, a fully connected layer of 128, layer normalization, leaky ReLU, dropout 0.1, a fully connected layer of 64, layer normalization, leaky ReLU, dropout 0.1, a fully connected layer of 32, layer normalization, leaky ReLU, a fully connected layer of 1, and a sigmoid. Training uses Adam for 100 epochs, mini-batches of 128, learning rate 0.001, and an L2 penalty of 0. The shuffle is every epoch. The run is on the CPU, and the random stream is reset to seed 0 immediately before training. The loss is binary cross-entropy on the sigmoid probabilities, with each probability clipped to the range from 1e-7 to 1 − 1e-7.

A training row is labeled yes when the recording came from the legitimate tower and no when it came from a training rogue. The geometry in both rows still points at the legitimate tower, which is what the phone will do at trial time. Each phone that hears the legitimate tower and at least one training rogue contributes one yes row for every rogue it heard, so the two labels stay balanced. Phones that hear neither are dropped. The left-out rogue is recorded and scored after the fit. It does not enter the fit.

The training phones are a uniform draw inside the scene bounding box, seed 22, placed 1.5 m above the street. A street or a hillside is a single surface. A roof is a column with another surface more than 2.5 m below, and that column is skipped. A phone is kept when nothing is overhead and at least one horizontal direction reaches 20 m. Eight directions are cast, each capped at 80 m. A hit whose surface faces upward is the hillside, and that direction stays open. A phone boxed in by walls is dropped. The rogue sites are a uniform draw on the street, seed 97, more than 50 m from the legitimate tower and from each other. Every rogue antenna, including the neighbor and the left-out tower, is at the legitimate tower's own antenna height. Training stops if that antenna is under 0.3 m above the surface directly under the tower. A street within 0.3 m of the antenna height is skipped. The count typed in the dialog is the number of street towers in the fit. One more street site, 200 to 400 m from the tower, stays in the fit. The draw keeps that site off the 100 m east and 100 m north offset and off the 300 m east and 100 m north offset. The 1000 UE test transmits from the Rogue off the line row in the location table. One further site is the left-out tower. Empty uses a 1000 m square centered on the legitimate tower. Its phones are at 1.5 m and its rogue towers are at the tower height, including that same neighbor. The recordings are noiseless. During those recordings the path search is every type on and max depth 5. That search is restored to the window's search when training ends, and `path_settings.json` is left as it was. The location table is not moved by this draw.

The fit is saved in `Geometric_bearing_data/geom_network_<scene>.mat`. A Sionna trial loads the file named by the Tower network menu. Selected scene uses the trial scene. A manual choice uses another scene's file while the recording still comes from the selected scene. On Empty, a missing file keeps the straight-line delay and direction. MATLAB propagate keeps the network already inside the enrollment file. The current `enrolled.mat` has none, so a MATLAB trial uses that straight-line score.

On 16 November 2026 the Etoile file `geom_network_etoile.mat` held a network trained on 276 phones and 16 rogue towers, with the legitimate tower at `[-130, 20]`, height 49 m. Florence and Munich have tower files from that same period, trained before phones and rogues followed the street. The San Francisco file then on disk was saved on 19 November 2026 after that street rule: 300 phones drawn, 230 in the fit, 16 rogue towers, tower `[0, 0]`, height 40 m. The files a trial loads now are in `Geometric_bearing_data`. Empty, Etoile, Munich, Florence, and San Francisco were retrained on 3 December 2026. Each fit has 17 rogue towers, the street count plus the same-height neighbor. Empty kept 300 phones, Etoile 275, Munich 289, Florence 79, and San Francisco 230. The checks printed with the earlier files are in `PROJECT_LOG.md`. The earlier Etoile study that set this design, before the Etoile retrain, scored a 16-rogue network on two unseen 400-phone sets. On seed 113 the legitimate tower was heard by 389 phones, 330 at or above one half, median 1.000, and the left-out tower was heard by 397 phones, 3 at or above one half, median 0.000. On seed 149 a new rogue was heard by 369 phones, 1 at or above one half, median 0.000, while the legitimate tower was heard by 383 phones, 317 at or above one half, median 1.000. Those counts belong to that earlier network. The Etoile file a trial loads now kept 275 phones and 17 rogue towers.

## The older path score

When the loaded enrollment has no geometric network, the path score is the worst of the four baselines. The straight-line gate uses the known Legitimate row, including its height, and the phone's east, north, and height. Both pairings have to sit within `sqrt(6) * sin(5°)`, about 0.213, of that direction. When they do, and when a saved line-of-sight chance is missing or is at least one half, the predicted delay is the slant range over the speed of light, and the predicted sines are the geometric east on both east baselines and the geometric north on both north baselines. The branch is `direct`.

When either pairing is outside that gate, an older bearing network can supply the delay in meters and the four sines. Its input is the phone's east, north, and height. The layers are 3, 16, 16, then one output per target, with tanh hidden units, trained by full-batch Adam for 2500 steps at learning rate 0.03 and an L2 penalty of 0.0001. A network with seven outputs also learned the excess delay and the chance the straight line is open. The branch is then `network`. If that network is missing, the same straight-line delay and sines are used, and the branch is `direct`.

Each baseline score is

`((measured delay − predicted delay) / sigmaTau)^2 + ((sine gap) / sigmaTheta)^2`

`sigmaTau` is one SSB delay bin. On the built-in 15 kHz carrier, `1/(240 * 15 kHz)` is about 278 ns or 83.3 m. `sigmaTheta` is `sin(5°)`, about 0.0872. The path score is the worst of the four baselines. It passes at or below 6. The window button no longer trains this network. It remains the score used when no geometric file is loaded.

## The early-arrival bound

The early-arrival bound is part of the bearing test. The network does not learn it. After either the chance or the older path score, the bound uses the known tower. The locked delay, times the speed of light, has to be at least the slant range minus one sample. A closer copy that locks early fails this bound. A copy that locks late, on the same horizontal direction, can still pass. That closer-copy hole is still open. The bound uses the known-tower slant. It does not use the network's delay.

## When a row is accepted

With a geometric network, the row is Accepted when all of these are true:

- The autoencoder score is at or below the file's pass line.
- The tower chance is at or above one half.
- The early-arrival bound passes.
- The branch is `geometric`.

The log names the chance "tower chance." The results table still calls the column Path. Path failed means the chance is below one half. Early arrival alone leaves the autoencoder and path cells green.

With the older score, the row is Accepted when all of these are true:

- The autoencoder score is at or below the file's pass line.
- The path score is at or below 6.
- The early-arrival bound passes.
- The branch is `direct` or `network`.

The check name says which part failed. When the bearing network is missing and the autoencoder is also over its line, the check says both. The results table colors each failed cell red.

## What the channel puts in the recording

MATLAB propagate uses one delay, gain `1 / max(horizontal distance, 1)`, and the east and north sines of the horizontal direction. The four antennas then get the phase steps of the square. This channel scores the network stored in the enrollment file.

Sionna sums the rays selected in Path settings. Each ray keeps its own delay, complex strength, east sine, and north sine. The phone locks one PSS in that sum and scores that lock. Rays that fall inside one PSS symbol stay mixed in that one lock.

Path settings has six switches and a max depth. Direct path is the line of sight, and it has zero interactions. Specular reflection is a mirror bounce. Diffuse reflection is a scattered bounce. The log lists both under wall bounces. Refraction is a ray through a surface. Diffraction is a bend at a corner or wedge, and edge diffraction is a bend at an edge. The log lists both under corner bend. Max depth is the most interactions one ray may contain, from 0 to 5. Depth 0 leaves the direct path when that switch is on. Depth 2 allows a ray with two interactions. Depth 5 allows five. A bounce or a bend still needs depth of at least 1.

The saved search in this folder turns every switch on and sets max depth to 5. The log prints that as `Sionna paths: direct on, specular on, diffuse on, refraction on, diffraction on, edge diffraction on, max depth 5.` A script that never loads the saved file uses the built-in search: direct path, specular reflection, and diffraction on, max depth 2. Tower-network training uses every switch and max depth 5 for its own recordings, then restores this search.

Product trials and autoencoder enrollment add noise at 20 dB SNR, with an independent draw on each antenna. Tower-network training does not add that noise. Random wake-up changes where the recording starts. After the start is removed, the delay is the flight time again.

The enrolled tower position from the three observer delays is still stored. The path prediction uses the known Legitimate row. The TDOA position remains in the file as `modelPos`.
