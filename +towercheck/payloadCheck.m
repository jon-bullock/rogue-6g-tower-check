function [R, phones] = payloadCheck(locations, seed, wake, channel, scene, towerHeight, phoneHeight)
% Trial 2 on the test carrier. Same phones and seeds. Enrollment is not involved.
% wake is "fixed" or "random". channel is "matlab" or "sionna".
% scene is a Sionna scene, or "empty".
% Heights are meters above the ground. Zero keeps the ground-level link.
if nargin < 1
    locations = "current";
end
if nargin < 2
    seed = 11;
end
if nargin < 3
    wake = "fixed";
end
if nargin < 4
    channel = "matlab";
end
if nargin < 5
    scene = "empty";
end
if nargin < 6
    towerHeight = 0;
end
if nargin < 7
    phoneHeight = 0;
end
[R, phones] = towercheck.trial2(locations, seed, "payload", wake, channel, scene, towerHeight, phoneHeight);
end
