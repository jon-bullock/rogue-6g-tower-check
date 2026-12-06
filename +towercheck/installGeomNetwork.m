function S = installGeomNetwork(channel)
% Store the geometric tower network in the selected enrollment.
% The autoencoder and the stored waveforms stay as they are.
if nargin < 1 || strlength(string(channel)) == 0
    channel = "sionna";
end
channel = towercheck.parseChannel(channel);
modelFile = fullfile(towercheck.dataFolder("bearing"), "geom_network.mat");
if ~isfile(modelFile)
    error("towercheck:geom", "geom_network.mat is missing from Geometric_bearing_data.");
end
model = load(modelFile);
S = towercheck.readEnrollment(channel);
bearing.kind = "geometric";
bearing.net = model.net;
bearing.xMean = model.xMean;
bearing.xStd = model.xStd;
bearing.inputOrder = model.inputOrder;
bearing.pass = 0.5;
bearing.towerPos = model.legitPos;
bearing.towerH = model.legitH;
bearing.scene = "etoile";
bearing.channel = "sionna";
bearing.nTrain = 300;
bearing.nRogue = 16;
S.bearing = bearing;
save(towercheck.enrollmentFile(channel), "S", "-v7.3");
fprintf("Saved the geometric tower network in %s. The autoencoder was left in place.\n", ...
    towercheck.enrollmentFile(channel));
fprintf("%s\n", towercheck.bearingSentence(S));
end
