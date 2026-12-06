function fig = trialGui()
% Window for rerunning one trial from the saved enrollment.
% From the Matlab folder: openTrialGui
% openTrialGui closes an old window and clears loaded functions first.
here = fileparts(mfilename("fullpath"));
addpath(here);

fig = uifigure(Name="Tower check trials", Position=centeredPosition());
grid = uigridlayout(fig, [1 3]);
grid.ColumnWidth = {420, '1.2x', '1x'};
grid.Padding = [12 12 12 12];
grid.ColumnSpacing = 14;

left = uigridlayout(grid, [24 1]);
left.RowHeight = {22, '1x', 22, 28, 22, 28, 22, 28, 22, 28, 22, 28, 22, 28, 36, 22, 28, 22, 28, 36, 36, 36, 36, 44};
left.RowSpacing = 6;

uilabel(left, Text="Trial");
trialList = uilistbox(left, ...
    Items=["Legitimate tower, phone moves (Trial 2)", ...
           "Copied waveform at another site (Trial 3)", ...
           "Both transmitters (Trial 4)", ...
           "Adversary turned down (Trial 4b)", ...
           "Other radio at the legitimate site (Trial 5)", ...
           "Closer copy with inserted delay (Limit)", ...
           "1000 UE Test"], ...
    ItemsData=["t2", "t3", "t4", "t4b", "t5", "lim", "t1000"], ...
    Value="t2");

uilabel(left, Text="Data");
dataDrop = uidropdown(left, ...
    Items=["Enrolled data", "Different data"], ...
    ItemsData=["enrolled", "payload"], ...
    Value="payload");

uilabel(left, Text="Wake-up");
wakeDrop = uidropdown(left, ...
    Items=["Fixed frame", "Random wake-up"], ...
    ItemsData=["fixed", "random"], ...
    Value="random");

uilabel(left, Text="Channel");
channelDrop = uidropdown(left, ...
    Items=["MATLAB propagate", "Sionna"], ...
    ItemsData=["matlab", "sionna"], ...
    Value="matlab");

uilabel(left, Text="Enrollment");
enrollDrop = uidropdown(left, ...
    Items=["MATLAB enrollment", "Sionna enrollment"], ...
    ItemsData=["matlab", "sionna"], ...
    Value="matlab");

[sceneNames, sceneLabels] = towercheck.sceneCatalog();
uilabel(left, Text="Scene");
sceneDrop = uidropdown(left, ...
    Items=sceneLabels, ...
    ItemsData=sceneNames, ...
    Value="empty", ...
    Enable="off");
uilabel(left, Text="Tower network");
netDrop = uidropdown(left, ...
    Items="Selected scene", ...
    ItemsData="scene", ...
    Value="scene", ...
    Enable="off");
refreshNetworks();
signalBtn = uibutton(left, Text="Signal settings", ButtonPushedFcn=@openSignal);
pathOpts = towercheck.loadPathSettings();
signalOpts = towercheck.loadSignalSettings();
fig.CloseRequestFcn = @rememberPaths;

uilabel(left, Text="Locations");
locDrop = uidropdown(left, ...
    Items=["Table locations", "Random locations"], ...
    ItemsData=["current", "random"], ...
    Value="current");

uilabel(left, Text="Seed");
seedRow = uigridlayout(left, [1 2]);
seedRow.ColumnWidth = {'2.2x', 72};
seedRow.Padding = [0 0 0 0];
seedRow.ColumnSpacing = 6;
seedDrop = uidropdown(seedRow, ...
    Items=["11", "2", "3", "5", ...
           "1401 (Empty scene, 1000 UE test)", ...
           "1501 (Etoile, 1000 UE test)", ...
           "1601 (Munich, 1000 UE test)", ...
           "1701 (Florence, 1000 UE test)", ...
           "1801 (San Francisco, 1000 UE test)"], ...
    ItemsData=[11, 2, 3, 5, 1401, 1501, 1601, 1701, 1801], ...
    Value=11, ...
    ValueChangedFcn=@applyListedSeed);
seedBox = uieditfield(seedRow, "text", Value="11");

viewBtn = uibutton(left, Text="Open scene", ButtonPushedFcn=@openScene, Enable="off");
runBtn = uibutton(left, Text="Run this trial", ButtonPushedFcn=@runTrial);
enrollBtn = uibutton(left, Text="Rebuild autoencoder", ButtonPushedFcn=@rebuildEnrollment);
bearingBtn = uibutton(left, Text="Enroll bearing", ButtonPushedFcn=@enrollBearingNetwork);
status = uilabel(left, Text="Ready. Choose the MATLAB or Sionna enrollment, then run one trial.", WordWrap="on");

phoneTable = towercheck.normalizePlaces(towercheck.defaultPlaces("t2"));
observerTable = towercheck.normalizePlaces(towercheck.defaultObservers());
rogueTable = towercheck.normalizePlaces(towercheck.defaultRogues());
openPhones = phoneTable;
openObservers = observerTable;
openRogues = rogueTable;
sceneFitted = false;
shownTrial = "t2";
pickedRows = [];

locPanel = uigridlayout(grid, [4 1]);
locPanel.RowHeight = {96, 28, '1x', 36};
locPanel.RowSpacing = 4;
locPanel.Padding = [0 0 0 0];
placeNote = uilabel(locPanel, Text=trialNote("t2"), WordWrap="on");
btnRow = uigridlayout(locPanel, [1 4]);
btnRow.ColumnWidth = {'1x', '1x', '1x', '1x'};
btnRow.Padding = [0 0 0 0];
btnRow.ColumnSpacing = 8;
addUeBtn = uibutton(btnRow, Text="Add UE", ButtonPushedFcn=@addUe);
addTxBtn = uibutton(btnRow, Text="Add transmitter", ButtonPushedFcn=@addTransmitter);
addObsBtn = uibutton(btnRow, Text="Add observer", ButtonPushedFcn=@addObserver);
removeBtn = uibutton(btnRow, Text="Remove", ButtonPushedFcn=@removePlace);
locTable = uitable(locPanel, ...
    Data=towercheck.normalizePlaces([observerTable; rogueTable; phoneTable]), ...
    ColumnEditable=[false, true, true, true, true, true], ...
    ColumnName=["Label", "Role", "East (m)", "North (m)", "Height (m)", "Show"], ...
    ColumnWidth={150, 150, 80, 80, 90, 70}, ...
    SelectionChangedFcn=@rememberRows, ...
    CellEditCallback=@lockFixedEdit);
sceneBtnRow = uigridlayout(locPanel, [1 3]);
sceneBtnRow.ColumnWidth = {'1x', '1x', '1x'};
sceneBtnRow.Padding = [0 0 0 0];
sceneBtnRow.ColumnSpacing = 8;
saveBtn = uibutton(sceneBtnRow, Text="Save scene defaults", ButtonPushedFcn=@saveScene, Enable="off");
openDefaultsBtn = uibutton(sceneBtnRow, Text="Open scene defaults", ButtonPushedFcn=@openSceneDefaults);
pathBtn = uibutton(sceneBtnRow, Text="Path settings", ButtonPushedFcn=@openPaths, Enable="off");
results = uigridlayout(grid, [2 1]);
results.RowHeight = {280, '1x'};
results.RowSpacing = 8;
results.Padding = [0 0 0 0];
logBox = uitextarea(results, Editable="off", ...
    Value="Select a trial and press Run this trial.");
scoreTable = uitable(results, ColumnSortable=true);

trialList.ValueChangedFcn = @syncMenus;
channelDrop.ValueChangedFcn = @onChannel;
sceneDrop.ValueChangedFcn = @onScene;
syncMenus();

    function syncMenus(~, ~)
        id = string(trialList.Value);
        entered = id ~= shownTrial;
        if entered
            splitTable();
            shownTrial = id;
            showLocations();
        end
        on = trialList.Value == "t2" || trialList.Value == "t5";
        locDrop.Enable = on;
        seedOn = on || trialList.Value == "t1000";
        seedDrop.Enable = seedOn;
        seedBox.Enable = seedOn;
        placeNote.Text = trialNote(id);
        if entered && id == "t1000"
            seed = applySceneSeed();
            if ~isnan(seed)
                status.Text = "1000 UE Test uses seed " + seed + " for this scene.";
            end
        end
        if channelDrop.Value == "sionna"
            sceneDrop.Enable = "on";
            netDrop.Enable = "on";
            viewBtn.Enable = "on";
            pathBtn.Enable = "on";
            saveBtn.Enable = string(sceneDrop.Value) ~= "empty";
        else
            sceneDrop.Enable = "off";
            netDrop.Enable = "off";
            viewBtn.Enable = "off";
            pathBtn.Enable = "off";
            saveBtn.Enable = "off";
        end
    end

    function refreshNetworks()
        [names, labels] = towercheck.savedNetworks();
        current = string(netDrop.Value);
        netDrop.Items = ["Selected scene"; labels];
        netDrop.ItemsData = ["scene"; names];
        if any(string(netDrop.ItemsData) == current)
            netDrop.Value = current;
        else
            netDrop.Value = "scene";
        end
    end

    function openPaths(~, ~)
        updated = editPaths(pathOpts);
        if isempty(updated)
            return
        end
        pathOpts = updated;
        try
            towercheck.savePathSettings(pathOpts);
            status.Text = towercheck.pathSentence(pathOpts);
        catch ME
            status.Text = towercheck.pathSentence(pathOpts) + " " + string(ME.message);
        end
    end

    function openSignal(~, ~)
        updated = editSignal(signalOpts);
        if isempty(updated)
            return
        end
        signalOpts = updated;
        try
            towercheck.saveSignalSettings(signalOpts);
            status.Text = towercheck.signalSentence(signalOpts);
        catch ME
            status.Text = towercheck.signalSentence(signalOpts) + " " + string(ME.message);
        end
    end

    function useRunOptions()
        towercheck.pathOptions(pathOpts);
        towercheck.signalOptions(signalOpts);
        towercheck.networkChoice(netDrop.Value);
    end

    function resetRunOptions()
        towercheck.pathOptions("reset");
        towercheck.signalOptions("reset");
        towercheck.networkChoice("reset");
    end

    function rememberPaths(~, ~)
        try
            towercheck.savePathSettings(pathOpts);
        catch
        end
        try
            towercheck.saveSignalSettings(signalOpts);
        catch
        end
        delete(fig);
    end

    function openScene(~, ~)
        scene = sceneDrop.Value;
        sceneLabel = sceneDrop.Items(sceneDrop.ItemsData == scene);
        places = currentPlaces();
        if ~any(places.Show)
            status.Text = "Check a row in the location table to show it in the 3D view.";
            return
        end
        setBusy("Opening " + sceneLabel + " in the browser.");
        useRunOptions();
        pathCleaner = onCleanup(@() resetRunOptions()); %#ok<NASGU>
        try
            viewScene(scene, 0, 0, places);
            status.Text = "Opened " + sceneLabel + " in the browser. " + towercheck.pathSentence(pathOpts);
        catch ME
            logBox.Value = splitlines(string(ME.message));
            status.Text = "Scene view stopped.";
        end
        setReady();
    end

    function runTrial(~, ~)
        useRunOptions();
        pathCleaner = onCleanup(@() resetRunOptions()); %#ok<NASGU>
        loc = locDrop.Value;
        seed = seedNumber(seedBox.Value);
        if ~isfinite(seed)
            status.Text = "Seed needs to be a whole number. The list includes 11, 2, 3, 5, 1401, 1501, 1601, 1701, and 1801.";
            return
        end
        data = dataDrop.Value;
        wake = wakeDrop.Value;
        channel = channelDrop.Value;
        scene = sceneDrop.Value;
        enrollment = enrollDrop.Value;
        which = trialList.Value;
        places = currentPlaces();
        label = trialList.Items(trialList.ItemsData == which);
        if enrollment == "sionna"
            enrollName = "Sionna enrollment";
        else
            enrollName = "MATLAB enrollment";
        end
        if channel == "sionna"
            sceneLabel = sceneDrop.Items(sceneDrop.ItemsData == scene);
            busy = "Running " + label + " on the " + enrollName + " with Sionna (" + sceneLabel + ").";
        else
            busy = "Running " + label + " on the " + enrollName + ".";
        end
        setBusy(busy);
        progressDlg = openProgress(fig, string(label), busy);
        progressCleaner = onCleanup(@() endProgress(progressDlg)); %#ok<NASGU>
        towercheck.progressNote(@(msg, frac) showEnrollmentProgress(progressDlg, status, msg, frac));
        try
            closeResultFigures();
            switch which
                case "t2"
                    [report, R] = captureCall(@() towercheck.trial2(loc, seed, data, wake, channel, scene, 0, 0, places, enrollment));
                case "t3"
                    [report, R] = captureCall(@() towercheck.trial3(data, wake, channel, scene, 0, 0, places, enrollment));
                case "t4"
                    [report, R] = captureCall(@() towercheck.trial4(data, wake, channel, scene, 0, 0, places, enrollment));
                case "t4b"
                    [report, R] = captureCall(@() towercheck.trial4b(data, wake, channel, scene, 0, 0, places, enrollment));
                case "t5"
                    [report, R] = captureCall(@() towercheck.trial5(loc, seed, data, wake, channel, scene, 0, 0, places, enrollment));
                case "lim"
                    [report, R] = captureCall(@() towercheck.limitCheck(data, wake, channel, scene, 0, 0, places, enrollment));
                case "t1000"
                    [report, R] = captureCall(@() towercheck.trial1000(seed, data, wake, channel, scene, places, enrollment));
            end
            if which == "t1000"
                logBox.Value = splitlines(string(report));
                scoreTable.Data = R;
                scoreTable.ColumnName = R.Properties.VariableNames;
                towercheck.paintScores(scoreTable, R);
                status.Text = "Finished " + label + ".";
                setReady();
                return
            end
            towercheck.progressNote("Building the results table.", 0.98);
            [extra, compareTable] = captureCall(@() towercheck.showComparison(R));
            logBox.Value = splitlines(string(report) + string(extra));
            scoreTable.Data = compareTable;
            scoreTable.ColumnName = ["Case", "Autoencoder", "Path", "Check"];
            towercheck.paintScores(scoreTable, compareTable);
            status.Text = "Finished " + label + ".";
        catch ME
            logBox.Value = splitlines(string(ME.message));
            scoreTable.Data = table();
            towercheck.paintScores(scoreTable, table());
            status.Text = "Stopped.";
        end
        setReady();
    end

    function rebuildEnrollment(~, ~)
        channel = channelDrop.Value;
        if channel == "sionna"
            [catalog, labels] = towercheck.sceneCatalog();
            selected = string(sceneDrop.Value);
            short = sceneTitle(selected, catalog, labels);
            choice = uiconfirm(fig, ...
                "This trains the autoencoder for " + short + " and writes Autoencoder_Data/enrolled_sionna_" + selected + ".mat. Choose scenes to train more than one. enrolled.mat stays in place.", ...
                "Rebuild autoencoder", ...
                Options=["This scene", "Choose scenes", "Cancel"], ...
                DefaultOption="This scene", ...
                CancelOption="Cancel");
            if choice == "Cancel"
                return
            end
            if choice == "This scene"
                names = selected;
            else
                names = chooseRebuildScenes(catalog, labels, selected);
                if isempty(names)
                    status.Text = "No scenes chosen.";
                    return
                end
            end
            busy = "Rebuilding the autoencoder for " + strjoin(sceneTitle(names, catalog, labels), ", ") + ".";
        else
            names = "empty";
            prompt = "This retrains the autoencoder on the MATLAB tap and replaces Autoencoder_Data/enrolled.mat. The Sionna autoencoders stay in place. It records at the Observer rows in the location table.";
            busy = "Rebuilding the MATLAB autoencoder. This records 200 copies at each observer.";
            choice = uiconfirm(fig, prompt, "Rebuild autoencoder", ...
                Options=["Rebuild", "Cancel"], ...
                DefaultOption="Cancel", ...
                CancelOption="Cancel");
            if choice ~= "Rebuild"
                return
            end
        end
        useRunOptions();
        pathCleaner = onCleanup(@() resetRunOptions()); %#ok<NASGU>
        setBusy(busy);
        progressDlg = openProgress(fig, "Rebuild autoencoder", busy);
        progressCleaner = onCleanup(@() endProgress(progressDlg)); %#ok<NASGU>
        reports = strings(0, 1);
        try
            if channel == "sionna"
                for k = 1:numel(names)
                    scene = string(names(k));
                    places = placesForRebuild(scene);
                    prefix = "";
                    if numel(names) > 1
                        prefix = "Scene " + k + " of " + numel(names) + ". ";
                    end
                    towercheck.progressNote(@(msg, frac) showEnrollmentProgress(progressDlg, status, prefix + string(msg), frac));
                    [report, ~] = captureCall(@() towercheck.enroll(channel, scene, places));
                    reports = [reports; splitlines(string(report))]; %#ok<AGROW>
                end
                status.Text = "Autoencoder saved for " + strjoin(names, ", ") + ".";
            else
                towercheck.progressNote(@(msg, frac) showEnrollmentProgress(progressDlg, status, string(msg), frac));
                [report, S] = captureCall(@() towercheck.enroll(channel, "empty", currentPlaces()));
                reports = splitlines(string(report));
                status.Text = "Autoencoder saved. Pass line " + sprintf("%.3g", S.gammaV2) + ".";
            end
            logBox.Value = reports;
            scoreTable.Data = table();
            towercheck.paintScores(scoreTable, table());
        catch ME
            logBox.Value = [reports; splitlines(string(ME.message))];
            scoreTable.Data = table();
            towercheck.paintScores(scoreTable, table());
            status.Text = "Autoencoder rebuild stopped.";
        end
        setReady();
    end

    function places = placesForRebuild(scene)
        % The scene on screen uses the table. Another scene uses its saved rows.
        % A scene with no saved list uses the open-field observers, moved inside its mesh.
        scene = string(scene);
        if scene == string(sceneDrop.Value)
            places = currentPlaces();
            return
        end
        if scene == "empty"
            places = towercheck.normalizePlaces([openObservers; openPhones]);
            return
        end
        [~, ~, ~, found] = towercheck.loadSceneDefaults(scene);
        if found
            places = towercheck.enrollmentPlaces(scene);
            return
        end
        base = towercheck.normalizePlaces([openObservers; openPhones]);
        [movedEast, movedNorth, movedHeight] = towercheck.placeInScene(scene, base.East, base.North);
        base.East = movedEast;
        base.North = movedNorth;
        base.Height = movedHeight;
        places = base;
    end

    function setBusy(message)
        status.Text = message;
        runBtn.Enable = "off";
        enrollBtn.Enable = "off";
        bearingBtn.Enable = "off";
        viewBtn.Enable = "off";
        pathBtn.Enable = "off";
        signalBtn.Enable = "off";
        addUeBtn.Enable = "off";
        addTxBtn.Enable = "off";
        addObsBtn.Enable = "off";
        removeBtn.Enable = "off";
        locTable.Enable = "off";
        trialList.Enable = "off";
        dataDrop.Enable = "off";
        wakeDrop.Enable = "off";
        channelDrop.Enable = "off";
        enrollDrop.Enable = "off";
        sceneDrop.Enable = "off";
        netDrop.Enable = "off";
        locDrop.Enable = "off";
        seedDrop.Enable = "off";
        seedBox.Enable = "off";
        saveBtn.Enable = "off";
        openDefaultsBtn.Enable = "off";
        fig.Pointer = "watch";
        drawnow
    end

    function setReady()
        runBtn.Enable = "on";
        enrollBtn.Enable = "on";
        bearingBtn.Enable = "on";
        addUeBtn.Enable = "on";
        addTxBtn.Enable = "on";
        addObsBtn.Enable = "on";
        removeBtn.Enable = "on";
        locTable.Enable = "on";
        trialList.Enable = "on";
        signalBtn.Enable = "on";
        dataDrop.Enable = "on";
        wakeDrop.Enable = "on";
        channelDrop.Enable = "on";
        enrollDrop.Enable = "on";
        openDefaultsBtn.Enable = "on";
        fig.Pointer = "arrow";
        syncMenus();
        drawnow
    end

    function enrollBearingNetwork(~, ~)
        channel = channelDrop.Value;
        scene = sceneDrop.Value;
        if channel ~= "sionna"
            status.Text = "Choose Sionna. The tower network is trained on the selected scene, including Empty.";
            return
        end
        sample = towercheck.askGeomTrain();
        if isempty(sample)
            status.Text = "Bearing enrollment cancelled.";
            return
        end
        busy = "Training the tower network on " + string(scene) + ". The enrollment file stays as it is.";
        setBusy(busy);
        progressDlg = openProgress(fig, "Enroll bearing", busy);
        progressCleaner = onCleanup(@() endProgress(progressDlg)); %#ok<NASGU>
        towercheck.progressNote(@(msg, frac) showEnrollmentProgress(progressDlg, status, msg, frac));
        try
            [report, S] = captureCall(@() towercheck.enrollGeom(channel, scene, currentPlaces(), sample));
            logBox.Value = splitlines(string(report));
            scoreTable.Data = table();
            towercheck.paintScores(scoreTable, table());
            status.Text = "Tower network saved for " + string(scene) + ". Trained on " + sprintf("%d", S.bearing.nTrain) + " phones. The enrollment was left in place.";
            refreshNetworks();
        catch ME
            logBox.Value = splitlines(string(ME.message));
            scoreTable.Data = table();
            towercheck.paintScores(scoreTable, table());
            status.Text = "Bearing enrollment stopped.";
        end
        setReady();
    end

    function places = currentPlaces()
        splitTable();
        showLocations();
        places = locTable.Data;
    end

    function splitTable()
        T = towercheck.normalizePlaces(locTable.Data);
        role = string(T.Role);
        observerTable = T(role == "Observer", :);
        rogueTable = T(isRogueRole(role), :);
        phoneTable = T(role ~= "Observer" & ~isRogueRole(role), :);
        rogueTable = towercheck.applyFixedRogues(rogueTable, sceneFitted);
        if ~sceneFitted
            openObservers = observerTable;
            openRogues = rogueTable;
            openPhones = phoneTable;
        end
    end

    function showLocations()
        locTable.Data = towercheck.applyFixedRogues(stackLocations(observerTable, rogueTable, phoneTable), sceneFitted);
    end

    function keep = isRogueRole(role)
        role = string(role);
        keep = role == "Rogue off the line" | role == "Rogue on the line" | role == "Closer rogue";
    end

    function addUe(~, ~)
        addRow("UE");
    end

    function addObserver(~, ~)
        addRow("Observer");
    end

    function addTransmitter(~, ~)
        addRow("Legitimate");
    end

    function addRow(role)
        if towercheck.isFixedRogue(role)
            status.Text = "Rogue on the line stays at [0, 500]. Closer rogue stays at [0, -200].";
            return
        end
        splitTable();
        extra = towercheck.normalizePlaces(table(string(role), 0, 0, 0, ...
            VariableNames=["Role", "East", "North", "Height"]));
        try
            if sceneFitted && string(sceneDrop.Value) ~= "empty"
                [movedEast, movedNorth, movedHeight] = towercheck.placeInScene(string(sceneDrop.Value), extra.East, extra.North);
                extra.East = movedEast;
                extra.North = movedNorth;
                extra.Height = movedHeight;
            elseif channelDrop.Value == "sionna" && string(sceneDrop.Value) ~= "empty"
                extra.Height = towercheck.groundHeights(string(sceneDrop.Value), extra.East, extra.North);
            end
        catch ME
            status.Text = "Could not place the new row. " + string(ME.message);
            return
        end
        if string(role) == "Observer"
            observerTable = [observerTable; extra];
            if ~sceneFitted
                openObservers = [openObservers; extra];
            end
        elseif isRogueRole(role)
            rogueTable = [rogueTable; extra];
            if ~sceneFitted
                openRogues = [openRogues; extra];
            end
        else
            phoneTable = [phoneTable; extra];
            if ~sceneFitted
                openPhones = [openPhones; extra];
            end
        end
        showLocations();
        status.Text = "Added " + role + " at [" + extra.East + ", " + extra.North + "]. Edit the east and north.";
    end

    function removePlace(~, ~)
        rows = selectedRows();
        if isempty(rows)
            status.Text = "Select a row in the location table, then press Remove.";
            return
        end
        T = towercheck.normalizePlaces(locTable.Data);
        removed = string(T.Role(rows));
        T(rows, :) = [];
        locTable.Data = T;
        splitTable();
        showLocations();
        pickedRows = [];
        if any(towercheck.isFixedRogue(removed)) && all(towercheck.isFixedRogue(removed))
            status.Text = "Rogue on the line stays at [0, 500]. Closer rogue stays at [0, -200].";
        elseif any(towercheck.isFixedRogue(removed))
            status.Text = "Removed the selected location. Rogue on the line and the closer rogue stay in the table.";
        else
            status.Text = "Removed the selected location.";
        end
    end

    function lockFixedEdit(~, evt)
        if isempty(evt.Indices)
            return
        end
        row = evt.Indices(1);
        col = evt.Indices(2);
        T = towercheck.normalizePlaces(locTable.Data);
        vars = T.Properties.VariableNames;
        edited = string(vars{col});
        if edited == "Label"
            return
        end
        if edited == "Show"
            splitTable();
            return
        end
        role = string(T.Role(row));
        previous = string(evt.PreviousData);
        if towercheck.isFixedRogue(role) && edited == "Height"
            meters = typedMeters(evt.NewData);
            if ~isscalar(meters) || ~isfinite(meters) || meters < 0
                restored = typedMeters(evt.PreviousData);
                if ~isscalar(restored) || ~isfinite(restored) || restored < 0
                    restored = 0;
                end
                T.Height(row) = restored;
                locTable.Data = T;
                status.Text = "Rogue height has to be zero or greater.";
                return
            end
            locTable.Data = T;
            splitTable();
            showLocations();
            status.Text = role + " height is " + meters + " m. East and north stay put.";
            return
        end
        if towercheck.isFixedRogue(role) || towercheck.isFixedRogue(previous) || towercheck.isFixedRogue(string(evt.NewData))
            if edited == "Role"
                T.Role(row) = categorical(previous, towercheck.placeRoleNames(), Protected=true);
                T.Label = towercheck.placeLabels(T);
            else
                T.(vars{col})(row) = double(evt.PreviousData);
            end
            locTable.Data = T;
            splitTable();
            showLocations();
            if sceneFitted
                status.Text = "That rogue keeps the site chosen for this scene.";
            else
                status.Text = "Rogue on the line stays at [0, 500]. Closer rogue stays at [0, -200].";
            end
            return
        end
        if edited == "Role" || edited == "East" || edited == "North" || edited == "Height"
            locTable.Data = T;
            splitTable();
            showLocations();
        end
    end

    function onChannel(~, ~)
        enrollDrop.Value = channelDrop.Value;
        syncMenus();
        if channelDrop.Value == "sionna" && string(sceneDrop.Value) ~= "empty"
            placeAll();
        elseif sceneFitted
            restoreField("MATLAB propagate uses the open-field sites and height 0.");
        elseif channelDrop.Value == "sionna"
            status.Text = "The empty scene uses the sites in the table.";
        else
            status.Text = "MATLAB propagate uses the sites in the table.";
        end
    end

    function onScene(~, ~)
        if channelDrop.Value ~= "sionna"
            return
        end
        if string(sceneDrop.Value) == "empty"
            saveBtn.Enable = "off";
            if sceneFitted
                restoreField("The empty scene keeps the open-field sites and height 0.");
            else
                status.Text = "The empty scene uses the sites in the table.";
            end
        else
            saveBtn.Enable = "on";
            placeAll();
        end
        if string(trialList.Value) == "t1000"
            seed = applySceneSeed();
            if ~isnan(seed)
                status.Text = status.Text + " Seed " + seed + ".";
            end
        end
    end

    function seed = applySceneSeed()
        % The recorded 1000-phone draw for this scene. Other scenes keep the typed seed.
        seed = recordedSceneSeed(string(sceneDrop.Value));
        if isnan(seed)
            return
        end
        seedBox.Value = string(seed);
        if any(double(seedDrop.ItemsData) == seed)
            seedDrop.Value = seed;
        end
    end

    function placeAll()
        scene = string(sceneDrop.Value);
        [savedObservers, savedRogues, savedPhones, found] = towercheck.loadSceneDefaults(scene);
        if found
            observerTable = savedObservers;
            rogueTable = savedRogues;
            phoneTable = savedPhones;
            sceneFitted = true;
            showLocations();
            status.Text = "Using the locations saved for " + scene + ". Every trial uses this list.";
            return
        end
        east = [openObservers.East; openRogues.East; openPhones.East];
        north = [openObservers.North; openRogues.North; openPhones.North];
        setBusy("Placing each row inside " + scene + ".");
        try
            [placedEast, placedNorth, placedHeight] = towercheck.placeInScene(scene, east, north);
        catch ME
            setReady();
            status.Text = "Could not place the rows. " + string(ME.message);
            return
        end
        moved = abs(placedEast - east) > 1e-3 | abs(placedNorth - north) > 1e-3;
        cursor = 0;
        observerTable = writePlacement(openObservers, placedEast, placedNorth, placedHeight, cursor);
        cursor = height(openObservers);
        rogueTable = writePlacement(openRogues, placedEast, placedNorth, placedHeight, cursor);
        cursor = cursor + height(openRogues);
        phoneTable = writePlacement(openPhones, placedEast, placedNorth, placedHeight, cursor);
        sceneFitted = true;
        showLocations();
        setReady();
        if any(moved)
            status.Text = "Rows outside " + scene + " were moved inside. Height is the surface plus 0.5 m.";
        else
            status.Text = "Every row was already inside " + scene + ". Height is the surface plus 0.5 m.";
        end
    end

    function saveScene(~, ~)
        scene = string(sceneDrop.Value);
        if channelDrop.Value ~= "sionna" || scene == "empty"
            status.Text = "Choose a Sionna scene, then save its locations.";
            return
        end
        splitTable();
        towercheck.saveSceneDefaults(scene, observerTable, rogueTable, phoneTable);
        showLocations();
        status.Text = "Saved these locations for " + scene + ". Every trial uses this list.";
    end

    function openSceneDefaults(~, ~)
        file = fullfile(towercheck.dataFolder("settings"), "scene_defaults.json");
        if ~isfile(file)
            status.Text = "scene_defaults.json is not in Settings yet.";
            return
        end
        winopen(file);
        status.Text = "Opened Settings/scene_defaults.json. Choose the scene again after you save an edit.";
    end

    function placed = writePlacement(source, east, north, meters, cursor)
        placed = source;
        n = height(source);
        placed.East = east(cursor + (1:n));
        placed.North = north(cursor + (1:n));
        placed.Height = meters(cursor + (1:n));
    end

    function restoreField(note)
        if ~sceneFitted
            status.Text = note;
            return
        end
        observerTable = openObservers;
        rogueTable = openRogues;
        phoneTable = openPhones;
        observerTable.Height(:) = 0;
        rogueTable.Height(:) = 0;
        phoneTable.Height(:) = 0;
        sceneFitted = false;
        showLocations();
        status.Text = note;
    end

    function rememberRows(~, evt)
        if isprop(evt, "Selection") && ~isempty(evt.Selection)
            pickedRows = unique(evt.Selection(:, 1));
        elseif isprop(evt, "Indices") && ~isempty(evt.Indices)
            pickedRows = unique(evt.Indices(:, 1));
        end
    end

    function rows = selectedRows()
        rows = [];
        sel = locTable.Selection;
        if ~isempty(sel)
            rows = unique(sel(:, 1));
            return
        end
        rows = unique(pickedRows);
    end

    function closeResultFigures()
        others = findall(0, "Type", "figure");
        for k = 1:numel(others)
            if others(k) ~= fig
                close(others(k));
            end
        end
    end

    function applyListedSeed(src, ~)
        % The list picks a recorded seed. The number box is what the trial uses.
        seedBox.Value = string(src.Value);
    end
end

function chosen = editPaths(current)
% Popup for the Sionna path switches. Cancel leaves the previous search in place.
chosen = [];
current = towercheck.defaultPaths(current);
dlg = uifigure(Name="Sionna paths", WindowStyle="modal", Resize="off", Position=[0 0 380 460]);
movegui(dlg, "center");
dlg.UserData = false;
g = uigridlayout(dlg, [9 1]);
g.RowHeight = {44, 28, 28, 28, 28, 28, 28, 28, 36};
g.Padding = [12 12 12 12];
uilabel(g, Text="These switches apply to Run this trial, Rebuild autoencoder, and Open scene. They are kept the next time this window opens.", WordWrap="on");
losBox = uicheckbox(g, Text="Direct path", Value=current.los);
specBox = uicheckbox(g, Text="Specular reflection", Value=current.specularReflection);
diffuseBox = uicheckbox(g, Text="Diffuse reflection", Value=current.diffuseReflection);
refractBox = uicheckbox(g, Text="Refraction", Value=current.refraction);
diffractBox = uicheckbox(g, Text="Diffraction", Value=current.diffraction);
edgeBox = uicheckbox(g, Text="Edge diffraction", Value=current.edgeDiffraction);
depthRow = uigridlayout(g, [1 2]);
depthRow.ColumnWidth = {160, "1x"};
depthRow.Padding = [0 0 0 0];
uilabel(depthRow, Text="Max depth");
depthBox = uispinner(depthRow, Limits=[0 5], Step=1, Value=current.maxDepth, RoundFractionalValues="on");
btnRow = uigridlayout(g, [1 2]);
btnRow.Padding = [0 0 0 0];
btnRow.ColumnWidth = {"1x", "1x"};
uibutton(btnRow, Text="OK", ButtonPushedFcn=@(~, ~) acceptPaths(dlg));
uibutton(btnRow, Text="Cancel", ButtonPushedFcn=@(~, ~) delete(dlg));
uiwait(dlg);
if ~isvalid(dlg) || ~isequal(dlg.UserData, true)
    if isvalid(dlg)
        delete(dlg);
    end
    return
end
chosen = towercheck.defaultPaths(struct( ...
    "los", losBox.Value, ...
    "specularReflection", specBox.Value, ...
    "diffuseReflection", diffuseBox.Value, ...
    "refraction", refractBox.Value, ...
    "diffraction", diffractBox.Value, ...
    "edgeDiffraction", edgeBox.Value, ...
    "maxDepth", depthBox.Value));
delete(dlg);
end

function acceptPaths(dlg)
dlg.UserData = true;
uiresume(dlg);
end

function chosen = editSignal(current)
% Popup for the carrier, the cell, and the two radios. Cancel leaves the previous signal in place.
chosen = [];
current = towercheck.defaultSignal(current);
carriers = towercheck.signalCarriers();
dlg = uifigure(Name="Signal settings", WindowStyle="modal", Resize="off", Position=[0 0 460 640]);
movegui(dlg, "center");
dlg.UserData = false;
g = uigridlayout(dlg, [11 1]);
g.RowHeight = {44, 28, 28, 28, 22, 28, 28, 22, 28, 28, 36};
g.Padding = [12 12 12 12];
g.RowSpacing = 6;
uilabel(g, Text="These settings build the waveform. Sionna uses the carrier frequency. A trial warns when they differ from the autoencoder. Rebuild autoencoder to train on them. They are kept the next time this window opens.", WordWrap="on");
carrierBox = uidropdown(g, Items=[carriers.label], ItemsData=[carriers.id], Value=string(current.carrierId));
freqRow = pairRow(g);
uilabel(freqRow, Text="Frequency (GHz)");
freqBox = uieditfield(freqRow, "numeric", Limits=[0.4 6], Value=current.fcHz / 1e9);
uilabel(freqRow, Text="Cell ID");
cellBox = uispinner(freqRow, Limits=[0 1007], Step=1, Value=current.nCellID, RoundFractionalValues="on");
periodBox = uidropdown(g, Items=["5 ms", "10 ms", "20 ms", "40 ms", "80 ms", "160 ms"], ...
    ItemsData=[5 10 20 40 80 160], Value=current.ssbPeriodMs);
uilabel(g, Text="Legitimate radio");
legitA = pairRow(g);
uilabel(legitA, Text="Offset (Hz)");
cfoBox = uieditfield(legitA, "numeric", Limits=[-5000 5000], Value=current.cfoHz);
uilabel(legitA, Text="Amplitude imbalance");
ampBox = uieditfield(legitA, "numeric", Limits=[0 0.5], Value=current.ampImbalance);
legitB = pairRow(g);
uilabel(legitB, Text="Phase imbalance (deg)");
phaseBox = uieditfield(legitB, "numeric", Limits=[-45 45], Value=current.phaseImbalanceDeg);
uilabel(legitB, Text="Nonlinearity");
nlBox = uieditfield(legitB, "numeric", Limits=[0 0.5], Value=current.nonlinearity);
uilabel(g, Text="Other radio, used by Trial 5");
otherA = pairRow(g);
uilabel(otherA, Text="Offset (Hz)");
otherCfoBox = uieditfield(otherA, "numeric", Limits=[-5000 5000], Value=current.otherCfoHz);
uilabel(otherA, Text="Amplitude imbalance");
otherAmpBox = uieditfield(otherA, "numeric", Limits=[0 0.5], Value=current.otherAmpImbalance);
otherB = pairRow(g);
uilabel(otherB, Text="Phase imbalance (deg)");
otherPhaseBox = uieditfield(otherB, "numeric", Limits=[-45 45], Value=current.otherPhaseImbalanceDeg);
uilabel(otherB, Text="Nonlinearity");
otherNlBox = uieditfield(otherB, "numeric", Limits=[0 0.5], Value=current.otherNonlinearity);
btnRow = uigridlayout(g, [1 2]);
btnRow.Padding = [0 0 0 0];
btnRow.ColumnWidth = {"1x", "1x"};
uibutton(btnRow, Text="OK", ButtonPushedFcn=@(~, ~) acceptPaths(dlg));
uibutton(btnRow, Text="Cancel", ButtonPushedFcn=@(~, ~) delete(dlg));
uiwait(dlg);
if ~isvalid(dlg) || ~isequal(dlg.UserData, true)
    if isvalid(dlg)
        delete(dlg);
    end
    return
end
chosen = towercheck.defaultSignal(struct( ...
    "carrierId", carrierBox.Value, ...
    "fcHz", freqBox.Value * 1e9, ...
    "nCellID", cellBox.Value, ...
    "ssbPeriodMs", periodBox.Value, ...
    "cfoHz", cfoBox.Value, ...
    "ampImbalance", ampBox.Value, ...
    "phaseImbalanceDeg", phaseBox.Value, ...
    "nonlinearity", nlBox.Value, ...
    "otherCfoHz", otherCfoBox.Value, ...
    "otherAmpImbalance", otherAmpBox.Value, ...
    "otherPhaseImbalanceDeg", otherPhaseBox.Value, ...
    "otherNonlinearity", otherNlBox.Value));
delete(dlg);
end

function row = pairRow(parent)
row = uigridlayout(parent, [1 4]);
row.ColumnWidth = {150, "1x", 150, "1x"};
row.Padding = [0 0 0 0];
row.ColumnSpacing = 8;
end

function T = stackLocations(observers, rogues, places)
% Every block gets Label, Role, East, North, Height, and Show before the join.
T = [towercheck.normalizePlaces(observers); towercheck.normalizePlaces(rogues); towercheck.normalizePlaces(places)];
end

function dlg = openProgress(parent, title, message)
dlg = uiprogressdlg(parent, Title=title, Message=message, ...
    Indeterminate="off", Value=0, Cancelable="off");
drawnow
end

function showEnrollmentProgress(dlg, statusLabel, message, fraction)
if isempty(dlg) || ~isvalid(dlg)
    return
end
dlg.Message = char(message);
statusLabel.Text = char(message);
if isempty(fraction) || ~isscalar(fraction) || ~isfinite(fraction)
    dlg.Indeterminate = "on";
else
    dlg.Indeterminate = "off";
    dlg.Value = min(1, max(0, double(fraction)));
end
drawnow limitrate
end

function endProgress(dlg)
towercheck.progressNote([]);
if ~isempty(dlg) && isvalid(dlg)
    close(dlg);
end
end

function [report, out] = captureCall(fh)
% Run one call and keep its Command Window text. A nested function cannot do this itself.
report = evalc("out = fh();");
end

function seed = seedNumber(value)
% A menu seed or a whole number typed into the seed field.
seed = str2double(strtrim(string(value)));
if ~isscalar(seed) || ~isfinite(seed) || seed ~= round(seed)
    seed = NaN;
end
end

function meters = typedMeters(value)
% A height typed in the table. A number stays a number. Text is read as meters.
if isstring(value) || ischar(value)
    meters = str2double(string(value));
    return
end
meters = double(value);
end

function label = sceneTitle(scene, names, labels)
% Short scene name from the catalog label.
scene = string(scene);
label = strings(size(scene));
for k = 1:numel(scene)
    idx = find(names == scene(k), 1);
    if isempty(idx)
        label(k) = scene(k);
        continue
    end
    text = replace(string(labels(idx)), " (no bounding box)", "");
    cut = strfind(text, "  x [");
    if ~isempty(cut)
        text = extractBefore(text, cut(1));
    end
    label(k) = text;
end
end

function marked = defaultRebuildScenes(names, selected)
% Saved scenes start highlighted, and the scene on screen stays in that set.
selected = string(selected);
marked = strings(0, 1);
for k = 1:numel(names)
    scene = string(names(k));
    if scene == "empty"
        found = false;
    else
        [~, ~, ~, found] = towercheck.loadSceneDefaults(scene);
    end
    if found || scene == selected
        marked(end + 1, 1) = scene; %#ok<AGROW>
    end
end
if isempty(marked)
    marked = selected;
end
end

function chosen = chooseRebuildScenes(names, labels, selected)
% One checkbox per scene. A click toggles that scene and leaves the others.
chosen = strings(0, 1);
names = string(names(:));
marked = defaultRebuildScenes(names, selected);
dlg = uifigure(Name="Choose scenes", WindowStyle="modal", Resize="off", Position=[0 0 420 640]);
movegui(dlg, "center");
state.names = names;
state.checks = gobjects(numel(names), 1);
dlg.UserData = state;
dlg.CloseRequestFcn = @(src, ~) cancelChoose(src);
g = uigridlayout(dlg, [3 1]);
g.RowHeight = {56, '1x', 40};
g.Padding = [12 12 12 12];
uilabel(g, Text="Check each scene to train. A click changes that scene only. Each scene gets its own autoencoder file. A scene without saved locations uses the open-field observers, moved inside that mesh.", WordWrap="on");
panel = uipanel(g, BorderType="none", Scrollable="on");
inner = uigridlayout(panel, [numel(names) 1]);
inner.RowHeight = repmat({26}, 1, numel(names));
inner.Padding = [0 0 0 0];
inner.RowSpacing = 2;
short = sceneTitle(names, names, labels);
for k = 1:numel(names)
    state.checks(k) = uicheckbox(inner, Text=short(k), Value=any(marked == names(k)));
end
dlg.UserData = state;
row = uigridlayout(g, [1 2]);
row.ColumnWidth = {'1x', '1x'};
row.Padding = [0 0 0 0];
uibutton(row, Text="Rebuild", ButtonPushedFcn=@(~, ~) acceptChoose(dlg));
uibutton(row, Text="Cancel", ButtonPushedFcn=@(~, ~) cancelChoose(dlg));
uiwait(dlg);
if isvalid(dlg)
    chosen = string(dlg.UserData);
    chosen = chosen(:);
    chosen = chosen(strlength(chosen) > 0);
    delete(dlg);
end
end

function acceptChoose(dlg)
state = dlg.UserData;
keep = false(numel(state.checks), 1);
for k = 1:numel(state.checks)
    keep(k) = logical(state.checks(k).Value);
end
dlg.UserData = state.names(keep);
uiresume(dlg);
end

function cancelChoose(dlg)
dlg.UserData = strings(0, 1);
uiresume(dlg);
end

function seed = recordedSceneSeed(scene)
% The 1000-phone draw recorded for a scene. Other scenes have none.
names = ["empty", "etoile", "munich", "florence", "san_francisco"];
seeds = [1401, 1501, 1601, 1701, 1801];
idx = find(names == string(scene), 1);
if isempty(idx)
    seed = NaN;
    return
end
seed = seeds(idx);
end

function note = trialNote(which)
% Short table note, plus one sentence for the trial selected in the list.
shared = "One table for every trial. East, north, and height are meters. Show chooses the rows Open scene draws. A trial still scores every row. ";
switch string(which)
    case "t2"
        extra = "Trial 2 transmits from the legitimate tower to the UE rows, three times each. Random locations draws four phones at height 0.";
    case "t3"
        extra = "Trial 3 copies the waveform from Rogue off the line, then from Rogue on the line, at the height on each row. On the open field, Rogue on the line stays at [0, 500].";
    case "t4"
        extra = "Trial 4 scores each UE from the legitimate tower and from Rogue off the line. Both scores use the legitimate tower.";
    case "t4b"
        extra = "Trial 4b uses those same two transmitters and turns the rogue power down.";
    case "t5"
        extra = "Trial 5 puts another radio at the legitimate site and scores the UE rows, three times each. Random locations draws four phones at height 0.";
    case "lim"
        extra = "The closer copy transmits from Closer rogue, at the height on that row, and inserts delay. On the open field that rogue stays at [0, -200].";
    case "t1000"
        extra = "1000 UE Test draws 1000 phones from the Seed menu and scores each one from the legitimate tower and from Rogue off the line, at the height on that row. Both scores use the legitimate tower.";
    otherwise
        extra = "";
end
note = shared + extra;
end

function pos = centeredPosition()
w = 1880;
h = 980;
screen = get(groot, "ScreenSize");
w = min(w, max(1200, screen(3) - 40));
h = min(h, max(700, screen(4) - 80));
x = max(20, screen(1) + (screen(3) - w) / 2);
y = max(20, screen(2) + (screen(4) - h) / 2);
pos = [x, y, w, h];
end
