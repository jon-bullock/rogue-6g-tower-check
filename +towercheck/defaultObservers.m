function T = defaultObservers()
% The three saved observers, on the ground. East and north are meters.
C = towercheck.constants();
n = size(C.observerPos, 1);
role = repmat("Observer", n, 1);
east = C.observerPos(:, 1);
north = C.observerPos(:, 2);
up = zeros(n, 1);
T = table(role, east, north, up, VariableNames=["Role", "East", "North", "Height"]);
end
