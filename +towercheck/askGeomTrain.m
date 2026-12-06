function sample = askGeomTrain()
% Ask how many phones and rogue towers to train. Cancel returns an empty sample.
answer = inputdlg( ...
    ["UE count", "Rogue towers"], ...
    "Enroll bearing", [1 48], ...
    ["300", "16"]);
if isempty(answer)
    sample = [];
    return
end
sample = towercheck.geomTrainSample(str2double(strtrim(answer{1})), str2double(strtrim(answer{2})));
end
