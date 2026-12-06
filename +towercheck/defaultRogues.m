function T = defaultRogues()
% The saved rogue towers, on the ground. East and north are meters.
% These rows are shared by every trial. An unedited table matches the saved sites.
% Rogue on the line and the closer rogue keep the coordinates in fixedRogueSites.
off = table(string("Rogue off the line"), 700, 300, 0, ...
    VariableNames=["Role", "East", "North", "Height"]);
T = [off; towercheck.fixedRogueSites()];
end
