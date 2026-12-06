function [R, phones] = trial5(locations, seed, data, wake, channel, scene, towerHeight, phoneHeight, places, enrollment)
% Other radio at the legitimate site. Same phones and three noise draws as Trial 2.
% locations is "current" or "random". seed places the random phones.
% data is "enrolled" or "payload". wake is "fixed" or "random".
% channel is "matlab" or "sionna". scene is a Sionna scene, or "empty".
% Heights are meters above the ground. Zero keeps the ground-level link.
% places is the location table. An empty places keeps the saved phones and [0, 0].
if nargin < 1 || strlength(string(locations)) == 0
    locations = "current";
end
if nargin < 2
    seed = 11;
end
if nargin < 3
    data = "enrolled";
end
if nargin < 4
    wake = "fixed";
end
if nargin < 5
    channel = "matlab";
end
if nargin < 6
    scene = "empty";
end
if nargin < 7
    towerHeight = 0;
end
if nargin < 8
    phoneHeight = 0;
end
if nargin < 9
    places = [];
end
if nargin < 10 || strlength(string(enrollment)) == 0
    enrollment = "matlab";
end
locations = string(locations);
wake = towercheck.parseWake(wake);
channel = towercheck.parseChannel(channel);
scene = towercheck.parseScene(scene);
towerHeight = towercheck.parseHeight(towerHeight);
phoneHeight = towercheck.parseHeight(phoneHeight);
towercheck.progressNote("Loading the enrollment.", 0);
S = towercheck.beginTrial(enrollment, scene, channel);
[phones, legitSites, P] = towercheck.phoneSites(S, places, "legitimate transmitter");
if locations == "random"
    rngState = rng;
    rng(seed, "twister");
    phones = towercheck.drawPhones(4, legitSites(1, :));
    rng(rngState);
elseif ~towercheck.hasPlaces(places)
    phones = towercheck.savedPhones();
elseif isempty(phones)
    error("towercheck:places", "Add a UE before running this trial.");
end
useTable = towercheck.hasPlaces(places);
if useTable && locations ~= "random"
    phoneH = towercheck.columnHeight(P, "phonesH", size(phones, 1), phoneHeight);
else
    phoneH = repmat(phoneHeight, size(phones, 1), 1);
end
legitH = towercheck.columnHeight(P, "legitH", size(legitSites, 1), towerHeight);
R = towercheck.emptyLog();
fprintf("\nOther radio at the legitimate site (%s)\n", locations);
[~, txOther] = towercheck.selectData(S, data);
towercheck.noteWake(wake);
towercheck.noteChannel(channel);
towercheck.noteScene(channel, scene);
if useTable
    towercheck.noteSiteHeights("Legitimate site", legitSites, legitH);
else
    towercheck.noteHeights(towerHeight, phoneHeight);
end
if size(legitSites, 1) == 1
    fprintf("Other radio stays at [%g,%g].\n", legitSites(1, :));
else
    fprintf("The other radio is scored at each legitimate site in the table.\n");
end
if useTable
    towercheck.printPlaces("UE", phones, false, phoneH);
else
    towercheck.printPlaces("UE", phones, false);
end
nPhone = size(phones, 1);
nTx = size(legitSites, 1);
nScore = nPhone * nTx * 3;
scored = 0;
for t = 1:nTx
    for u = 1:nPhone
        for rep = 1:3
            phoneName = towercheck.placeLabel("UE", u, false);
            if rep == 1
                towercheck.noteLink(channel, scene, phoneName, phones(u, :), phoneH(u), "Other radio", legitSites(t, :), legitH(t));
            end
            if nTx == 1
                name = sprintf("Other radio %s rep %d", phoneName, rep);
            else
                name = sprintf("Other radio [%g,%g] %s rep %d", legitSites(t, :), phoneName, rep);
            end
            scored = towercheck.progressStep(scored, nScore, "Scoring " + name);
            R = towercheck.scoreCapture(S, R, name, txOther, legitSites(t, :), phones(u, :), 0, wake, channel, scene, legitH(t), phoneH(u));
        end
    end
end
lineX = nan(3 * nPhone * nTx, 1);
lineY = nan(3 * nPhone * nTx, 1);
k = 0;
for t = 1:nTx
    for u = 1:nPhone
        k = k + 1;
        lineX(3 * k - 2) = legitSites(t, 1);
        lineY(3 * k - 2) = legitSites(t, 2);
        lineX(3 * k - 1) = phones(u, 1);
        lineY(3 * k - 1) = phones(u, 2);
    end
end
towercheck.progressNote("Drawing the map.", 1);
figure
plot(lineX, lineY, "--", "Color", [0.30 0.75 0.93])
hold on
plot(legitSites(:, 1), legitSites(:, 2), "b^", "MarkerSize", 10, "LineWidth", 1.5)
plot(phones(:, 1), phones(:, 2), "g.", "MarkerSize", 18)
towercheck.labelPhones(phones, "UE", false)
legend("Paths", "Legitimate site", "UEs", "Location", "best")
if nPhone == 4 && nTx == 1
    towercheck.finishMap("Other radio at the legitimate site, UE1 to UE4")
else
    towercheck.finishMap("Other radio at the legitimate site")
end
end
