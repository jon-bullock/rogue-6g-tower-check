function signal = signalOptions(arg)
% Transmission settings for the next enrollment or trial.
% No argument returns the settings chosen for this run, or [] for the built-in signal.
% A struct replaces them. "reset" returns to the built-in signal.
persistent chosen
if nargin >= 1
    if (isstring(arg) || ischar(arg)) && string(arg) == "reset"
        chosen = [];
    elseif isstruct(arg)
        chosen = towercheck.defaultSignal(arg);
    else
        error("towercheck:signal", "Signal options take a struct or ""reset"".");
    end
end
if isempty(chosen)
    signal = [];
else
    signal = chosen;
end
end
