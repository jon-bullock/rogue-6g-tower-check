clear; clc; close all;

%% Autoencoder fingerprint and the predicted path
% Each section can run on its own after enrollment has been saved.
% A trial section reloads that save and restarts the noise at the end of enrollment.
% Changing the location seed and running that section again repeats.
% The fingerprint is the trained autoencoder. The path score is the delay and the sine.
%% Setups the scene
C = towercheck.constants();            % positions and radio numbers
fprintf("Scene is set. Three observers, one legitimate site.\n");
figure
plot(C.observerPos(:,1), C.observerPos(:,2), "bo", "MarkerSize", 8, "LineWidth", 1.2)
hold on
plot(C.legitPos(1), C.legitPos(2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
xlabel("East (m) ->")
ylabel("North (m) ->")
title("Scene - three observers and the legitimate site")
legend("Observers", "Legitimate site", "Location", "best")
grid on
towercheck.sameMap

%% Creates ideal SB and Waveforms for Ideal, Legit, Rogue (txOther)
C = towercheck.constants();
rngWave = rng;                          % this figure must not move the trial noise
rng(42);
[txIdeal, fs, txLegit, txOther, ~] = towercheck.makeWaveforms(C);
rng(rngWave);
ref = towercheck.syncRef();
found = towercheck.findPssSss(txIdeal, ref);
fprintf("Cell ID %d. The value is C.nCellID in towercheck.constants.\n", C.nCellID);
fprintf("%s, %.3f GHz for antenna spacing. Channel bandwidth %g MHz.\n", ...
    C.frequencyRange, C.fc / 1e9, C.channelBandwidthMHz);
fprintf("SCS %g kHz, %d resource blocks. SSB %s, one block, period %g ms.\n", ...
    C.subcarrierSpacingKHz, C.nSizeGrid, C.ssbCase, C.ssbPeriodMs);
fprintf("Sample rate %.3f MHz. PSS found at sample %d.\n", fs / 1e6, found.pssUseful);
nShow = ref.nfft;
idxShow = found.pssUseful:(found.pssUseful + nShow - 1);
tShow = (0:nShow-1) / fs * 1e6;
figure
plot(tShow, real(txLegit(idxShow) - txIdeal(idxShow)), ...
     tShow, real(txOther(idxShow) - txIdeal(idxShow)))
xlabel("Time within the found PSS symbol (us)")
ylabel("Real part of (radio - ideal)")
title("Hardware leftover on the found PSS symbol")
legend("Legitimate radio", "Other radio", "Location", "best")
grid on

%% Check the delay meter
[delayedCheck, gotDelay] = towercheck.checkDelay();
figure
plot(real(delayedCheck), "b")
hold on
xline(gotDelay, "r--", "Measured delay")
xlabel("Sample")
ylabel("Real part")
title("Delay check: expected shift is 100 samples")
grid on

%% Check delay and bearing with no noise
% This section does not use the autoencoder.
% It sends the ideal waveform through a noiseless path, finds the PSS, and compares
% the delay and the sine of the bearing with the straight-line geometry.
% The fingerprint leftovers from that measurement are discarded. enrolled.mat is not loaded.
ueCheck = towercheck.checkGeometry();   % fixed phone plus four phones from seed 7
C = towercheck.constants();
nCheck = size(ueCheck, 1);
lineX = nan(3 * nCheck, 1);
lineY = nan(3 * nCheck, 1);
for k = 1:nCheck
    lineX(3 * k - 2) = C.legitPos(1);
    lineY(3 * k - 2) = C.legitPos(2);
    lineX(3 * k - 1) = ueCheck(k, 1);
    lineY(3 * k - 1) = ueCheck(k, 2);
end
figure
plot(lineX, lineY, "--", "Color", [0.30 0.75 0.93])
hold on
plot(C.legitPos(1), C.legitPos(2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
plot(ueCheck(1, 1), ueCheck(1, 2), "ms", "MarkerSize", 10, "LineWidth", 1.5)
plot(ueCheck(2:end, 1), ueCheck(2:end, 2), "g.", "MarkerSize", 18)
xlabel("East (m) ->")
ylabel("North (m) ->")
title("Geometry check - fixed phone and four random phones")
legend("Paths", "Legitimate site", "Fixed phone", "Random phones", "Location", "best")
grid on
towercheck.sameMap

%% Enroll the autoencoder (Trial 1)
% This is the section the trials reload. Run it again when the tower or the training changes.
% "matlab" records the single tap. "sionna" records the same 200 copies through enrollmentScene.
% "matlab" writes enrolled.mat. "sionna" writes enrolled_sionna.mat and leaves enrolled.mat in place.
% The three observers stay at the saved sites, height 0. The window can score with either file.
enrollmentChannel = "matlab";           % "matlab" or "sionna"
enrollmentScene = "empty";              % a name from towercheck.sceneCatalog, used when the channel is "sionna"
S = towercheck.enroll(enrollmentChannel, enrollmentScene);
figure
plot(S.trainLoss, "LineWidth", 1.2)
xlabel("Iteration")
ylabel("Mean squared error")
title("Autoencoder training loss")
grid on

figure
histogram(S.dHold, 10)
hold on
xline(S.gammaV2, "r--", "99th percentile")
xlabel("Autoencoder score")
ylabel("Count")
title("Autoencoder held-out scores")
grid on

figure
plot(S.observerPos(:, 1), S.observerPos(:, 2), "bo", "MarkerSize", 8, "LineWidth", 1.2)
hold on
plot(S.legitPos(1), S.legitPos(2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
plot(S.modelPos(1), S.modelPos(2), "cs", "MarkerSize", 9, "LineWidth", 1.5)
xlabel("East (m) ->")
ylabel("North (m) ->")
title("Trial 1 - enrolled coordinates")
legend("Observers", "Legitimate site", "Enrolled coordinates", "Location", "best")
grid on
towercheck.sameMap

%% Legitimate tower, phone moves (Trial 2)
% "current" uses the saved phones. "random" draws four new phones from trial2Seed.
% Running this section again with the same choice repeats the same twelve scores.
trial2Locations = "current";             % "current" or "random"
trial2Seed = 11;                         % used when the choice is random. Menu values: 11, 2, 3, 5, 1401 (Empty scene, 1000 UE test), 1501 (Etoile, 1000 UE test), 1601 (Munich, 1000 UE test), 1701 (Florence, 1000 UE test), 1801 (San Francisco, 1000 UE test). The field also accepts another whole number.
trial2Data = "enrolled";                 % "enrolled" or "payload"
trial2Wake = "fixed";                    % "fixed" or "random". Enrollment stays on the fixed frame
trial2Channel = "matlab";                % "matlab" or "sionna"
trial2Scene = "empty";                  % a name from towercheck.sceneCatalog, used when the channel is "sionna"
trial2TowerHeight = 0;                 % meters above the ground. Enrollment stays on the ground
trial2PhoneHeight = 0;
[R2, ueTrial2] = towercheck.trial2(trial2Locations, trial2Seed, trial2Data, trial2Wake, trial2Channel, trial2Scene, trial2TowerHeight, trial2PhoneHeight);

%% Different data, same SSB (payload check)
% Same phones and seeds as Trial 2. The carrier is built here and is not enrolled.
payloadLocations = "current";            % "current" or "random"
payloadSeed = 11;                        % used when the choice is random. Menu values: 11, 2, 3, 5, 1401 (Empty scene, 1000 UE test), 1501 (Etoile, 1000 UE test), 1601 (Munich, 1000 UE test), 1701 (Florence, 1000 UE test), 1801 (San Francisco, 1000 UE test). The field also accepts another whole number.
payloadWake = "fixed";                   % "fixed" or "random"
payloadChannel = "matlab";               % "matlab" or "sionna"
payloadScene = "empty";                 % a name from towercheck.sceneCatalog, used when the channel is "sionna"
payloadTowerHeight = 0;                % meters above the ground
payloadPhoneHeight = 0;
[Rpay, uePayload] = towercheck.payloadCheck(payloadLocations, payloadSeed, payloadWake, payloadChannel, payloadScene, payloadTowerHeight, payloadPhoneHeight);

%% Copied waveform at another site (Trial 3)
trial3Data = "enrolled";                 % "enrolled" or "payload"
trial3Wake = "fixed";                    % "fixed" or "random"
trial3Channel = "matlab";                % "matlab" or "sionna"
trial3Scene = "empty";                  % a name from towercheck.sceneCatalog, used when the channel is "sionna"
trial3TowerHeight = 0;                 % meters. The rogue uses the tower height
trial3PhoneHeight = 0;
R3 = towercheck.trial3(trial3Data, trial3Wake, trial3Channel, trial3Scene, trial3TowerHeight, trial3PhoneHeight);

%% Other radio at the legitimate site (Trial 5)
% Same four phones and three noise draws as Trial 2. The waveform is the other radio.
trial5Locations = "current";             % "current" or "random"
trial5Seed = 11;                         % used when the choice is random. Menu values: 11, 2, 3, 5, 1401 (Empty scene, 1000 UE test), 1501 (Etoile, 1000 UE test), 1601 (Munich, 1000 UE test), 1701 (Florence, 1000 UE test), 1801 (San Francisco, 1000 UE test). The field also accepts another whole number.
trial5Data = "enrolled";                 % "enrolled" or "payload"
trial5Wake = "fixed";                    % "fixed" or "random"
trial5Channel = "matlab";                % "matlab" or "sionna"
trial5Scene = "empty";                  % a name from towercheck.sceneCatalog, used when the channel is "sionna"
trial5TowerHeight = 0;                 % meters above the ground
trial5PhoneHeight = 0;
[R5, ueTrial5] = towercheck.trial5(trial5Locations, trial5Seed, trial5Data, trial5Wake, trial5Channel, trial5Scene, trial5TowerHeight, trial5PhoneHeight);

%% Both transmitters (Trial 4)
trial4Data = "enrolled";                 % "enrolled" or "payload"
trial4Wake = "fixed";                    % "fixed" or "random"
trial4Channel = "matlab";                % "matlab" or "sionna"
trial4Scene = "empty";                  % a name from towercheck.sceneCatalog, used when the channel is "sionna"
trial4TowerHeight = 0;                 % meters. Both transmitters use the tower height
trial4PhoneHeight = 0;
R4 = towercheck.trial4(trial4Data, trial4Wake, trial4Channel, trial4Scene, trial4TowerHeight, trial4PhoneHeight);

%% Adversary turned down (Trial 4b)
trial4bData = "enrolled";                % "enrolled" or "payload"
trial4bWake = "fixed";                   % "fixed" or "random"
trial4bChannel = "matlab";               % "matlab" or "sionna"
trial4bScene = "empty";                 % a name from towercheck.sceneCatalog, used when the channel is "sionna"
trial4bTowerHeight = 0;                % meters. Both transmitters use the tower height
trial4bPhoneHeight = 0;
R4b = towercheck.trial4b(trial4bData, trial4bWake, trial4bChannel, trial4bScene, trial4bTowerHeight, trial4bPhoneHeight);

%% Closer copy with inserted delay (Limit)
limitData = "enrolled";                  % "enrolled" or "payload"
limitWake = "fixed";                     % "fixed" or "random"
limitChannel = "matlab";                 % "matlab" or "sionna"
limitScene = "empty";                   % a name from towercheck.sceneCatalog, used when the channel is "sionna"
limitTowerHeight = 0;                  % meters. The rogue uses the tower height
limitPhoneHeight = 0;
Rlim = towercheck.limitCheck(limitData, limitWake, limitChannel, limitScene, limitTowerHeight, limitPhoneHeight);

%% Results table
% Uses the trial sections that have been run in this session.
R = towercheck.emptyLog();
if exist("R2", "var"), R = [R R2]; end
if exist("Rpay", "var"), R = [R Rpay]; end
if exist("R3", "var"), R = [R R3]; end
if exist("R5", "var"), R = [R R5]; end
if exist("R4", "var"), R = [R R4]; end
if exist("R4b", "var"), R = [R R4b]; end
if exist("Rlim", "var"), R = [R Rlim]; end
if isempty(R)
    fprintf("Run a trial section first.\n");
else
    resultTable = towercheck.showComparison(R);
    resultTable
end
