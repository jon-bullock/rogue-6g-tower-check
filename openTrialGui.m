% Open the trial window from the files on disk.
% From the Matlab folder: openTrialGui
% This file is a script. A clear inside trialGui cannot reload trialGui,
% because MATLAB keeps a function while that function is running.
clear; clc;

here = fileparts(mfilename("fullpath"));
addpath(here);
old = findall(0, "Type", "figure", "Name", "Tower check trials");
if ~isempty(old)
    close(old);
    drawnow;
end
clear functions
trialGui;
