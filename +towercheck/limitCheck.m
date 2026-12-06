function R = limitCheck(data, wake, channel, scene, towerHeight, phoneHeight, places, enrollment)
% Closer copy on the line of sight. The inserted delay is chosen for the first phone only.
% Later phones keep that rogue site and that same delay.
% places is the location table. An empty places keeps Loc1 (Original) at [0, -400].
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
assumed = [0, -400];
rogueCloser = [0, -200];
others = [towercheck.morePhones(assumed); 0, -80; 0, -600];
phones = [assumed; others];
legitSites = S.legitPos;
closerSites = rogueCloser;
P = struct();
if towercheck.hasPlaces(places)
    [phones, legitSites, P] = towercheck.phoneSites(S, places, "legitimate transmitter");
    phones = towercheck.needSite(phones, "UE");
    closerSites = towercheck.needSite(P.rogueCloser, "closer rogue");
    assumed = phones(1, :);
    others = phones(2:end, :);
end
phoneH = towercheck.columnHeight(P, "phonesH", size(phones, 1), phoneHeight);
legitH = towercheck.columnHeight(P, "legitH", size(legitSites, 1), towerHeight);
closerH = towercheck.columnHeight(P, "rogueCloserH", size(closerSites, 1), towerHeight);
S.legitPos = legitSites(1, :);
rogueCloser = closerSites(1, :);
extraDelayM = towercheck.slantRange(S.legitPos, assumed, legitH(1), phoneH(1)) ...
    - towercheck.slantRange(rogueCloser, assumed, closerH(1), phoneH(1));
R = towercheck.emptyLog();
fprintf("\nCloser copy with inserted delay\n");
[txLegit, ~] = towercheck.selectData(S, data);
towercheck.noteWake(wake);
towercheck.noteChannel(channel);
towercheck.noteScene(channel, scene);
if towercheck.hasPlaces(places)
    towercheck.noteSiteHeights("Legitimate site", legitSites, legitH);
    towercheck.noteSiteHeights("Closer rogue", closerSites, closerH);
else
    towercheck.noteHeights(towerHeight, phoneHeight);
end
fprintf("Closer rogue stays at [%g,%g] with %.1f m of delay aimed at Loc1 (Original).\n", ...
    rogueCloser, extraDelayM);
if towercheck.hasPlaces(places)
    towercheck.printPlaces("Loc", phones, true, phoneH);
else
    towercheck.printPlaces("Loc", phones, true);
end
nScore = size(phones, 1) * size(legitSites, 1) * size(closerSites, 1);
scored = 0;
for u = 1:size(phones, 1)
    phoneName = towercheck.placeLabel("Loc", u, u == 1);
    towercheck.noteLink(channel, scene, phoneName, phones(u, :), phoneH(u), "Closer rogue", rogueCloser, closerH(1));
    name = sprintf("Closer copy with inserted delay %s", phoneName);
    scored = towercheck.progressStep(scored, nScore, "Scoring " + name);
    R = towercheck.scoreCapture(S, R, name, txLegit, rogueCloser, phones(u, :), extraDelayM, wake, channel, scene, closerH(1), phoneH(u), legitH(1), legitSites(1, :));
end
for a = 1:size(legitSites, 1)
    for b = 1:size(closerSites, 1)
        if a == 1 && b == 1
            continue
        end
        delayB = towercheck.slantRange(legitSites(a, :), assumed, legitH(a), phoneH(1)) ...
            - towercheck.slantRange(closerSites(b, :), assumed, closerH(b), phoneH(1));
        for u = 1:size(phones, 1)
            phoneName = towercheck.placeLabel("Loc", u, u == 1);
            towercheck.noteLink(channel, scene, phoneName, phones(u, :), phoneH(u), "Closer rogue", closerSites(b, :), closerH(b));
            name = sprintf("Closer copy [%g,%g] from [%g,%g] %s", closerSites(b, :), legitSites(a, :), phoneName);
            scored = towercheck.progressStep(scored, nScore, "Scoring " + name);
            R = towercheck.scoreCapture(S, R, name, txLegit, closerSites(b, :), phones(u, :), delayB, wake, channel, scene, closerH(b), phoneH(u), legitH(a), legitSites(a, :));
        end
    end
end
fprintf("An accept is a false accept of this frozen rogue.\n");

towercheck.progressNote("Drawing the map.", 1);
figure
towercheck.plotLinks(S.legitPos, phones, [0.30 0.75 0.93])
hold on
towercheck.plotLinks(rogueCloser, phones, [0.49 0.18 0.56])
plot(S.legitPos(1), S.legitPos(2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
plot(rogueCloser(1), rogueCloser(2), "rd", "MarkerSize", 9, "LineWidth", 1.5)
plot(assumed(1), assumed(2), "ms", "MarkerSize", 10, "LineWidth", 1.5)
plot(others(:, 1), others(:, 2), "g.", "MarkerSize", 18)
towercheck.labelPhones(phones, "Loc", true)
legend("Path to the enrolled site", "Path to the rogue", "Legitimate site", "Closer rogue", ...
    "Loc1 (Original)", "Other locations", "Location", "best")
towercheck.finishMap("Closer copy aimed at Loc1 (Original)")
end
