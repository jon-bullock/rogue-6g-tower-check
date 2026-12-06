function R = trial3(data, wake, channel, scene, towerHeight, phoneHeight, places, enrollment)
% Copied waveform at a fixed rogue site. The site is chosen for the first phone.
% Later phones are scored against that same site, with no inserted delay.
% places is the location table. An empty places keeps the saved aim points.
% data is "enrolled" or "payload". wake is "fixed" or "random".
% channel is "matlab" or "sionna". scene is a Sionna scene, or "empty".
% Heights are meters above the ground. The rogue uses the tower height.
if nargin < 1
    data = "enrolled";
end
if nargin < 2
    wake = "fixed";
end
if nargin < 3
    channel = "matlab";
end
if nargin < 4
    scene = "empty";
end
if nargin < 5
    towerHeight = 0;
end
if nargin < 6
    phoneHeight = 0;
end
if nargin < 7
    places = [];
end
if nargin < 8 || strlength(string(enrollment)) == 0
    enrollment = "matlab";
end
wake = towercheck.parseWake(wake);
channel = towercheck.parseChannel(channel);
scene = towercheck.parseScene(scene);
towerHeight = towercheck.parseHeight(towerHeight);
phoneHeight = towercheck.parseHeight(phoneHeight);
towercheck.progressNote("Loading the enrollment.", 0);
S = towercheck.beginTrial(enrollment, scene, channel);
phonesOff = [-200, -400; towercheck.morePhones([-200, -400])];
phonesOn = [0, -400; towercheck.morePhones([0, -400])];
rogueOffSites = S.rogueOffAxis;
rogueOnSites = S.rogueOnLine;
legitSites = S.legitPos;
P = struct();
if towercheck.hasPlaces(places)
    [~, legitSites, P] = towercheck.phoneSites(S, places, "legitimate transmitter");
    phonesOff = towercheck.needSite(P.phonesOff, "UE off the line, or a UE");
    phonesOn = towercheck.needSite(P.phonesOn, "UE on the line, or a UE");
    rogueOffSites = towercheck.needSite(P.rogueOff, "rogue off the line");
    rogueOnSites = towercheck.needSite(P.rogueOn, "rogue on the line");
    S.legitPos = legitSites(1, :);
end
phoneOff = phonesOff(1, :);
othersOff = phonesOff(2:end, :);
phoneOn = phonesOn(1, :);
othersOn = phonesOn(2:end, :);
offH = towercheck.columnHeight(P, "phonesOffH", size(phonesOff, 1), phoneHeight);
onH = towercheck.columnHeight(P, "phonesOnH", size(phonesOn, 1), phoneHeight);
rogueOffH = towercheck.columnHeight(P, "rogueOffH", size(rogueOffSites, 1), towerHeight);
rogueOnH = towercheck.columnHeight(P, "rogueOnH", size(rogueOnSites, 1), towerHeight);
legitH = towercheck.columnHeight(P, "legitH", size(legitSites, 1), towerHeight);
phoneOffH = offH(1);
othersOffH = offH(2:end);
phoneOnH = onH(1);
othersOnH = onH(2:end);
S.rogueOffAxis = rogueOffSites(1, :);
S.rogueOnLine = rogueOnSites(1, :);
nScore = 2 + size(othersOff, 1) + size(othersOn, 1) ...
    + max(size(rogueOffSites, 1) - 1, 0) * size(phonesOff, 1) ...
    + max(size(rogueOnSites, 1) - 1, 0) * size(phonesOn, 1);
scored = 0;
R = towercheck.emptyLog();
fprintf("\nCopied waveform at another site\n");
[txLegit, ~] = towercheck.selectData(S, data);
towercheck.noteWake(wake);
towercheck.noteChannel(channel);
towercheck.noteScene(channel, scene);
shownOffH = [];
shownOnH = [];
if towercheck.hasPlaces(places)
    shownOffH = [phoneOffH; othersOffH];
    shownOnH = [phoneOnH; othersOnH];
    towercheck.noteSiteHeights("Legitimate site", legitSites, legitH);
    towercheck.noteSiteHeights("Off-line rogue", rogueOffSites, rogueOffH);
    towercheck.noteSiteHeights("On-line rogue", rogueOnSites, rogueOnH);
else
    towercheck.noteHeights(towerHeight, phoneHeight);
end
fprintf("Off-line rogue stays at [%g,%g].\n", S.rogueOffAxis);
towercheck.printPlaces("Loc", [phoneOff; othersOff], true, shownOffH);
fprintf("On-line rogue stays at [%g,%g].\n", S.rogueOnLine);
towercheck.printPlaces("Loc", [phoneOn; othersOn], true, shownOnH);
towercheck.noteLink(channel, scene, "Loc1 (Original)", phoneOff, phoneOffH, "Rogue off the line", S.rogueOffAxis, rogueOffH(1));
scored = towercheck.progressStep(scored, nScore, "Scoring the copied waveform off the line, Loc1");
R = towercheck.scoreCapture(S, R, "Copied waveform off the line Loc1 (Original)", txLegit, S.rogueOffAxis, phoneOff, 0, wake, channel, scene, rogueOffH(1), phoneOffH, legitH(1), legitSites(1, :));
towercheck.noteLink(channel, scene, "Loc1 (Original)", phoneOn, phoneOnH, "Rogue on the line", S.rogueOnLine, rogueOnH(1));
scored = towercheck.progressStep(scored, nScore, "Scoring the copied waveform on the line, Loc1");
R = towercheck.scoreCapture(S, R, "Copied waveform on the line of sight Loc1 (Original)", txLegit, S.rogueOnLine, phoneOn, 0, wake, channel, scene, rogueOnH(1), phoneOnH, legitH(1), legitSites(1, :));
for u = 1:size(othersOff, 1)
    name = sprintf("Copied waveform off the line %s", towercheck.placeLabel("Loc", u + 1, false));
    towercheck.noteLink(channel, scene, towercheck.placeLabel("Loc", u + 1, false), othersOff(u, :), othersOffH(u), "Rogue off the line", S.rogueOffAxis, rogueOffH(1));
    scored = towercheck.progressStep(scored, nScore, "Scoring " + name);
    R = towercheck.scoreCapture(S, R, name, txLegit, S.rogueOffAxis, othersOff(u, :), 0, wake, channel, scene, rogueOffH(1), othersOffH(u), legitH(1), legitSites(1, :));
end
for u = 1:size(othersOn, 1)
    name = sprintf("Copied waveform on the line of sight %s", towercheck.placeLabel("Loc", u + 1, false));
    towercheck.noteLink(channel, scene, towercheck.placeLabel("Loc", u + 1, false), othersOn(u, :), othersOnH(u), "Rogue on the line", S.rogueOnLine, rogueOnH(1));
    scored = towercheck.progressStep(scored, nScore, "Scoring " + name);
    R = towercheck.scoreCapture(S, R, name, txLegit, S.rogueOnLine, othersOn(u, :), 0, wake, channel, scene, rogueOnH(1), othersOnH(u), legitH(1), legitSites(1, :));
end
for b = 2:size(rogueOffSites, 1)
    for u = 1:size(phonesOff, 1)
        name = sprintf("Copied waveform off the line [%g,%g] %s", rogueOffSites(b, :), towercheck.placeLabel("Loc", u, u == 1));
        towercheck.noteLink(channel, scene, towercheck.placeLabel("Loc", u, u == 1), phonesOff(u, :), offH(u), "Rogue off the line", rogueOffSites(b, :), rogueOffH(b));
        scored = towercheck.progressStep(scored, nScore, "Scoring " + name);
        R = towercheck.scoreCapture(S, R, name, txLegit, rogueOffSites(b, :), phonesOff(u, :), 0, wake, channel, scene, rogueOffH(b), offH(u), legitH(1), legitSites(1, :));
    end
end
for b = 2:size(rogueOnSites, 1)
    for u = 1:size(phonesOn, 1)
        name = sprintf("Copied waveform on the line of sight [%g,%g] %s", rogueOnSites(b, :), towercheck.placeLabel("Loc", u, u == 1));
        towercheck.noteLink(channel, scene, towercheck.placeLabel("Loc", u, u == 1), phonesOn(u, :), onH(u), "Rogue on the line", rogueOnSites(b, :), rogueOnH(b));
        scored = towercheck.progressStep(scored, nScore, "Scoring " + name);
        R = towercheck.scoreCapture(S, R, name, txLegit, rogueOnSites(b, :), phonesOn(u, :), 0, wake, channel, scene, rogueOnH(b), onH(u), legitH(1), legitSites(1, :));
    end
end

phonesOff = [phoneOff; othersOff];
towercheck.progressNote("Drawing the maps.", 1);
figure
towercheck.plotLinks(S.legitPos, phonesOff, [0.30 0.75 0.93])
hold on
towercheck.plotLinks(S.rogueOffAxis, phonesOff, [0.85 0.33 0.10])
plot(S.legitPos(1), S.legitPos(2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
plot(S.rogueOffAxis(1), S.rogueOffAxis(2), "rd", "MarkerSize", 9, "LineWidth", 1.5)
plot(phoneOff(1), phoneOff(2), "ms", "MarkerSize", 10, "LineWidth", 1.5)
plot(othersOff(:, 1), othersOff(:, 2), "g.", "MarkerSize", 18)
towercheck.labelPhones(phonesOff, "Loc", true)
legend("Path to the enrolled site", "Path to the rogue", "Legitimate site", "Rogue", ...
    "Loc1 (Original)", "Other locations", "Location", "best")
if size(rogueOffSites, 1) > 1
    plot(rogueOffSites(2:end, 1), rogueOffSites(2:end, 2), "rd", "MarkerSize", 9, "LineWidth", 1.5)
end
if size(legitSites, 1) > 1
    plot(legitSites(2:end, 1), legitSites(2:end, 2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
end
towercheck.finishMap("Copied waveform off the line")

phonesOn = [phoneOn; othersOn];
figure
towercheck.plotLinks(S.legitPos, phonesOn, [0.30 0.75 0.93])
hold on
towercheck.plotLinks(S.rogueOnLine, phonesOn, [0.49 0.18 0.56])
plot(S.legitPos(1), S.legitPos(2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
plot(S.rogueOnLine(1), S.rogueOnLine(2), "rd", "MarkerSize", 9, "LineWidth", 1.5)
plot(phoneOn(1), phoneOn(2), "ms", "MarkerSize", 10, "LineWidth", 1.5)
plot(othersOn(:, 1), othersOn(:, 2), "g.", "MarkerSize", 18)
towercheck.labelPhones(phonesOn, "Loc", true)
legend("Path to the enrolled site", "Path to the rogue", "Legitimate site", "Rogue", ...
    "Loc1 (Original)", "Other locations", "Location", "best")
if size(rogueOnSites, 1) > 1
    plot(rogueOnSites(2:end, 1), rogueOnSites(2:end, 2), "rd", "MarkerSize", 9, "LineWidth", 1.5)
end
if size(legitSites, 1) > 1
    plot(legitSites(2:end, 1), legitSites(2:end, 2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
end
towercheck.finishMap("Copied waveform on the line of sight")
end
