function carrier = signalCarrier(id)
% One legal carrier row. An unknown id returns the 10 MHz Case A carrier.
carriers = towercheck.signalCarriers();
carrier = carriers(1);
if nargin < 1 || strlength(string(id)) == 0
    return
end
id = string(id);
for k = 1:numel(carriers)
    if carriers(k).id == id
        carrier = carriers(k);
        return
    end
end
end
