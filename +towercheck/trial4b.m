function R = trial4b(data, wake, channel, scene, towerHeight, phoneHeight, places, enrollment)
% Adversary wave scaled down. The rogue site and each scale are chosen for the first phone.
% Later phones are scored at those same scales from that same rogue site.
% places is the location table. An empty places keeps Loc1 (Original) at [0, -80].
% data is "enrolled" or "payload". wake is "fixed" or "random".
% channel is "matlab" or "sionna". scene is a Sionna scene, or "empty".
% Heights are meters above the ground. Both transmitters use the tower height.
% The rogue copies that same waveform.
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
assumed = [0, -80];
others = towercheck.morePhones(assumed);
phones = [assumed; others];
legitSites = S.legitPos;
rogueSites = S.rogueOffAxis;
P = struct();
if towercheck.hasPlaces(places)
    [phones, legitSites, P] = towercheck.phoneSites(S, places, "legitimate transmitter");
    phones = towercheck.needSite(phones, "UE");
    rogueSites = towercheck.needSite(P.rogueOff, "rogue off the line");
    assumed = phones(1, :);
    others = phones(2:end, :);
end
phoneH = towercheck.columnHeight(P, "phonesH", size(phones, 1), phoneHeight);
legitH = towercheck.columnHeight(P, "legitH", size(legitSites, 1), towerHeight);
rogueH = towercheck.columnHeight(P, "rogueOffH", size(rogueSites, 1), towerHeight);
S.legitPos = legitSites(1, :);
S.rogueOffAxis = rogueSites(1, :);
scales = [1 0.7 0.5 0.3 0.2 0.1 0.05 0.03];   % full power, then steps down to 0.03
R = towercheck.emptyLog();
fprintf("\nAdversary turned down\n");
[txLegit, ~] = towercheck.selectData(S, data);
towercheck.noteWake(wake);
towercheck.noteChannel(channel);
towercheck.noteScene(channel, scene);
if towercheck.hasPlaces(places)
    towercheck.noteSiteHeights("Legitimate site", legitSites, legitH);
    towercheck.noteSiteHeights("Rogue", rogueSites, rogueH);
else
    towercheck.noteHeights(towerHeight, phoneHeight);
end
fprintf("Rogue stays at [%g,%g].\n", S.rogueOffAxis);
if towercheck.hasPlaces(places)
    towercheck.printPlaces("Loc", phones, true, phoneH);
else
    towercheck.printPlaces("Loc", phones, true);
end
nScore = size(phones, 1) * numel(scales) * size(legitSites, 1) * size(rogueSites, 1);
scored = 0;
for u = 1:size(phones, 1)
    phoneName = towercheck.placeLabel("Loc", u, u == 1);
    towercheck.noteLink(channel, scene, phoneName, phones(u, :), phoneH(u), "Legitimate", S.legitPos, legitH(1));
    towercheck.noteLink(channel, scene, phoneName, phones(u, :), phoneH(u), "Rogue off the line", S.rogueOffAxis, rogueH(1));
    for s = 1:numel(scales)
        name = sprintf("Adversary turned down %s, scale %.2f", ...
            towercheck.placeLabel("Loc", u, u == 1), scales(s));
        scored = towercheck.progressStep(scored, nScore, "Scoring " + name);
        R = towercheck.scoreSum(S, R, name, txLegit, S.legitPos, S.rogueOffAxis, phones(u, :), scales(s), wake, channel, scene, legitH(1), phoneH(u), rogueH(1));
    end
end
for a = 1:size(legitSites, 1)
    for b = 1:size(rogueSites, 1)
        if a == 1 && b == 1
            continue
        end
        for u = 1:size(phones, 1)
            phoneName = towercheck.placeLabel("Loc", u, u == 1);
            towercheck.noteLink(channel, scene, phoneName, phones(u, :), phoneH(u), "Legitimate", legitSites(a, :), legitH(a));
            towercheck.noteLink(channel, scene, phoneName, phones(u, :), phoneH(u), "Rogue off the line", rogueSites(b, :), rogueH(b));
            for s = 1:numel(scales)
                name = sprintf("Adversary turned down [%g,%g] rogue [%g,%g] %s, scale %.2f", ...
                    legitSites(a, :), rogueSites(b, :), towercheck.placeLabel("Loc", u, u == 1), scales(s));
                scored = towercheck.progressStep(scored, nScore, "Scoring " + name);
                R = towercheck.scoreSum(S, R, name, txLegit, legitSites(a, :), rogueSites(b, :), phones(u, :), scales(s), wake, channel, scene, legitH(a), phoneH(u), rogueH(b));
            end
        end
    end
end

towercheck.progressNote("Drawing the map.", 1);
figure
towercheck.plotLinks(S.legitPos, phones, [0.30 0.75 0.93])
hold on
towercheck.plotLinks(S.rogueOffAxis, phones, [0.85 0.33 0.10])
plot(S.legitPos(1), S.legitPos(2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
plot(S.rogueOffAxis(1), S.rogueOffAxis(2), "rd", "MarkerSize", 9, "LineWidth", 1.5)
plot(assumed(1), assumed(2), "ms", "MarkerSize", 10, "LineWidth", 1.5)
plot(others(:, 1), others(:, 2), "g.", "MarkerSize", 18)
towercheck.labelPhones(phones, "Loc", true)
legend("Path to legitimate", "Path to rogue", "Legitimate site", "Rogue", ...
    "Loc1 (Original)", "Other locations", "Location", "best")
towercheck.finishMap("Adversary turned down, Loc1 (Original) and later locations")
end
