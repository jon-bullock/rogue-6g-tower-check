function meters = slantRange(txPos, rxPos, txHeight, rxHeight)
% Straight-line distance, including the height difference. Ground level stays the flat range.
if nargin < 3
    txHeight = 0;
end
if nargin < 4
    rxHeight = 0;
end
txHeight = towercheck.parseHeight(txHeight);
rxHeight = towercheck.parseHeight(rxHeight);
horizontal = norm(txPos(1:2) - rxPos(1:2));
meters = hypot(horizontal, txHeight - rxHeight);
end
