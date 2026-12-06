function R = trial4(data, wake, channel, scene, towerHeight, phoneHeight, places, enrollment)
% Both transmitters. Each phone locks to the stronger arrival.
% places is the location table. An empty places keeps UE1 [0, -80] and UE2 [700, 220].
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
phones = [0, -80; 700, 220];
legitSites = S.legitPos;
rogueSites = S.rogueOffAxis;
P = struct();
if towercheck.hasPlaces(places)
    [phones, legitSites, P] = towercheck.phoneSites(S, places, "legitimate transmitter");
    phones = towercheck.needSite(phones, "UE");
    rogueSites = towercheck.needSite(P.rogueOff, "rogue off the line");
end
phoneH = towercheck.columnHeight(P, "phonesH", size(phones, 1), phoneHeight);
legitH = towercheck.columnHeight(P, "legitH", size(legitSites, 1), towerHeight);
rogueH = towercheck.columnHeight(P, "rogueOffH", size(rogueSites, 1), towerHeight);
R = towercheck.emptyLog();
fprintf("\nBoth transmitters\n");
[txLegit, ~] = towercheck.selectData(S, data);
towercheck.noteWake(wake);
towercheck.noteChannel(channel);
towercheck.noteScene(channel, scene);
if isequal(phones, [0, -80; 700, 220]) && size(legitSites, 1) == 1 && size(rogueSites, 1) == 1
    fprintf("UE1 is near the legitimate tower. UE2 is near the rogue.\n");
else
    fprintf("Each UE hears the legitimate tower and the rogue.\n");
end
if towercheck.hasPlaces(places)
    towercheck.noteSiteHeights("Legitimate site", legitSites, legitH);
    towercheck.noteSiteHeights("Rogue", rogueSites, rogueH);
    towercheck.printPlaces("UE", phones, false, phoneH);
else
    towercheck.noteHeights(towerHeight, phoneHeight);
    towercheck.printPlaces("UE", phones, false);
end
nScore = size(legitSites, 1) * size(rogueSites, 1) * size(phones, 1);
scored = 0;
for a = 1:size(legitSites, 1)
    for b = 1:size(rogueSites, 1)
        for u = 1:size(phones, 1)
            phoneName = towercheck.placeLabel("UE", u, false);
            towercheck.noteLink(channel, scene, phoneName, phones(u, :), phoneH(u), "Legitimate", legitSites(a, :), legitH(a));
            towercheck.noteLink(channel, scene, phoneName, phones(u, :), phoneH(u), "Rogue off the line", rogueSites(b, :), rogueH(b));
            if size(legitSites, 1) == 1 && size(rogueSites, 1) == 1
                name = sprintf("Both transmitters %s", phoneName);
            else
                name = sprintf("Both transmitters [%g,%g] and rogue [%g,%g] %s", ...
                    legitSites(a, :), rogueSites(b, :), phoneName);
            end
            scored = towercheck.progressStep(scored, nScore, "Scoring " + name);
            R = towercheck.scoreSum(S, R, name, txLegit, legitSites(a, :), rogueSites(b, :), phones(u, :), 1, wake, channel, scene, legitH(a), phoneH(u), rogueH(b));
        end
    end
end
S.legitPos = legitSites(1, :);
S.rogueOffAxis = rogueSites(1, :);

nPhone = size(phones, 1);
legitX = nan(3 * nPhone, 1);
legitY = nan(3 * nPhone, 1);
rogueX = nan(3 * nPhone, 1);
rogueY = nan(3 * nPhone, 1);
for u = 1:nPhone
    legitX(3 * u - 2) = S.legitPos(1);
    legitY(3 * u - 2) = S.legitPos(2);
    legitX(3 * u - 1) = phones(u, 1);
    legitY(3 * u - 1) = phones(u, 2);
    rogueX(3 * u - 2) = S.rogueOffAxis(1);
    rogueY(3 * u - 2) = S.rogueOffAxis(2);
    rogueX(3 * u - 1) = phones(u, 1);
    rogueY(3 * u - 1) = phones(u, 2);
end
towercheck.progressNote("Drawing the map.", 1);
figure
plot(legitX, legitY, "--", "Color", [0.30 0.75 0.93])
hold on
plot(rogueX, rogueY, "--", "Color", [0.85 0.33 0.10])
plot(S.legitPos(1), S.legitPos(2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
plot(S.rogueOffAxis(1), S.rogueOffAxis(2), "rd", "MarkerSize", 9, "LineWidth", 1.5)
plot(phones(:, 1), phones(:, 2), "g.", "MarkerSize", 18)
towercheck.labelPhones(phones, "UE", false)
legend("Path to legitimate", "Path to rogue", "Legitimate site", "Rogue", "UEs", "Location", "best")
if size(legitSites, 1) > 1
    plot(legitSites(2:end, 1), legitSites(2:end, 2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
end
if size(rogueSites, 1) > 1
    plot(rogueSites(2:end, 1), rogueSites(2:end, 2), "rd", "MarkerSize", 9, "LineWidth", 1.5)
end
if size(phones, 1) == 2 && size(legitSites, 1) == 1 && size(rogueSites, 1) == 1
    towercheck.finishMap("Both transmitters, UE1 and UE2")
else
    towercheck.finishMap("Both transmitters and the UEs")
end
end
