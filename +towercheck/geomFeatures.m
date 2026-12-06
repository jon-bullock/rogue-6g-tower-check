function row = geomFeatures(phoneE, phoneN, phoneH, towerE, towerN, towerH, tau, sines, spread, ratio, c)
% One row for the geometric tower network.
% Delay tau is in seconds. The tower coordinates are the expected tower.
dE = phoneE - towerE;
dN = phoneN - towerN;
dH = phoneH - towerH;
distance = sqrt(dE^2 + dN^2 + dH^2);
horizontal = hypot(dE, dN);
if horizontal < 1
    sinAz = 0;
    cosAz = 1;
else
    sinAz = -dE / horizontal;
    cosAz = -dN / horizontal;
end
if distance < 1
    sinEl = 0;
    cosEl = 1;
else
    sinEl = -dH / distance;
    cosEl = horizontal / distance;
end
excess = tau - distance / c;
row = [dE, dN, dH, distance, tau, excess, sines.east12, sines.east34, sines.north13, sines.north24, ...
    sinAz, cosAz, sinEl, cosEl, spread, ratio];
end
