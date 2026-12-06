function progressNote(message, fraction)
% Tell the window popup what is happening, when the window opened one.
% progressNote(fcn) sets that popup. progressNote([]) clears it.
% progressNote("__banner__", text) keeps that text in front of later notes.
% A script that never sets a popup keeps this silent.
persistent hook banner
if nargin == 0
    hook = [];
    banner = "";
    return
end
if isa(message, "function_handle")
    hook = message;
    return
end
if isempty(message)
    hook = [];
    banner = "";
    return
end
if string(message) == "__banner__"
    banner = "";
    if nargin >= 2 && (isstring(fraction) || ischar(fraction))
        banner = string(fraction);
    end
    return
end
if isempty(hook)
    return
end
if nargin < 2
    fraction = [];
end
if ~isstring(banner) || ~isscalar(banner)
    banner = "";
end
if strlength(banner) > 0
    message = banner + string(message);
end
hook(string(message), fraction);
end
