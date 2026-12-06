function [east, north] = horizontalSines(txPos, rxPos)
% East and north components of the horizontal direction from the phone to the tower.
% The two components are zero when the phone is under the tower.
dx = txPos(1) - rxPos(1);
dy = txPos(2) - rxPos(2);
horizontal = hypot(dx, dy);
if horizontal < 1
    east = 0;
    north = 0;
    return
end
east = dx / horizontal;
north = dy / horizontal;
end
