function T = fixedRogueSites()
% Rogue on the line and the closer rogue. These coordinates stay fixed.
role = ["Rogue on the line"; "Closer rogue"];
east = [0; 0];
north = [500; -200];
up = [0; 0];
T = table(role, east, north, up, VariableNames=["Role", "East", "North", "Height"]);
end
