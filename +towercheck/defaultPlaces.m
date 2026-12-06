function T = defaultPlaces(which)
% Starting east-north table for one trial. An unedited table matches the saved sites.
saved = towercheck.savedPhones();
switch string(which)
    case {"t2", "t5"}
        role = ["Legitimate"; repmat("UE", size(saved, 1), 1)];
        east = [0; saved(:, 1)];
        north = [0; saved(:, 2)];
    case "t3"
        off = [-200, -400; towercheck.morePhones([-200, -400])];
        on = [0, -400; towercheck.morePhones([0, -400])];
        role = ["Legitimate"; ...
            repmat("UE off the line", size(off, 1), 1); ...
            repmat("UE on the line", size(on, 1), 1)];
        east = [0; off(:, 1); on(:, 1)];
        north = [0; off(:, 2); on(:, 2)];
    case "t4"
        role = ["Legitimate"; "UE"; "UE"];
        east = [0; 0; 700];
        north = [0; -80; 220];
    case "t4b"
        phones = [0, -80; saved];
        role = ["Legitimate"; repmat("UE", size(phones, 1), 1)];
        east = [0; phones(:, 1)];
        north = [0; phones(:, 2)];
    case "lim"
        phones = [0, -400; towercheck.morePhones([0, -400]); 0, -80; 0, -600];
        role = ["Legitimate"; repmat("UE", size(phones, 1), 1)];
        east = [0; phones(:, 1)];
        north = [0; phones(:, 2)];
    otherwise
        error("towercheck:places", "No default locations for trial %s.", which);
end
up = zeros(size(east));
T = table(role, east, north, up, VariableNames=["Role", "East", "North", "Height"]);
end
