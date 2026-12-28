
model = 'AeroPilot_TP15';

load_system(model);

stopTime = 320;

altitudeProfile = [0 1000; 10 1180; 110 1020; 205 1250; 320 1250];
apProfile = [0 0; 5 1; 320 1];
altProfile = [0 0; 8 1; 320 1];
faultProfile = [0 0; 135 1; 155 0; 320 0];

out3D = simulateDemo(model, stopTime, altitudeProfile, apProfile, altProfile, faultProfile);

altitude = out3D.logsout.getElement('ActualAltitude').Values;
targetAltitude = out3D.logsout.getElement('TargetAltitude').Values;
pitch = out3D.logsout.getElement('PitchAngle').Values;
elevator = out3D.logsout.getElement('ElevatorAngle').Values;
mode = out3D.logsout.getElement('Mode').Values;

t = altitude.Time(:);

V = 70;

x = V * t;
y = zeros(size(t));
z = altitude.Data(:);

figure;

plot3(x, y, z, 'LineWidth', 2);

xlabel('Distance (m)');
ylabel('Deplacement lateral (m)');
zlabel('Altitude (m)');

grid on;
view(3);

assert(isequal(t, targetAltitude.Time(:)));
assert(isequal(t, pitch.Time(:)));
assert(isequal(t, elevator.Time(:)));
assert(isequal(t, mode.Time(:)));

targetAltitudeData = targetAltitude.Data(:);
pitchAngleData = pitch.Data(:);
elevatorAngleData = elevator.Data(:);
flightModeData = double(mode.Data(:));

fprintf('Modes observes : %s\n', mat2str(unique(flightModeData).'));

if ~any(flightModeData == 4)
    warning('Le mode degrade est absent.');
end

if ~any(flightModeData(t > 155) == 2 | flightModeData(t > 155) == 3)
    warning('Le suivi d altitude ne reprend pas apres la panne.');
end

% Rotation autour de Oy et transformation homogene

[~, k] = max(pitchAngleData);

theta = pitchAngleData(k);

T = [cos(theta), 0, -sin(theta), x(k);
     0,          1,  0,          y(k);
     sin(theta), 0,  cos(theta), z(k);
     0,          0,  0,          1];


%% Generation 3D et animation

exportVideo = false;
fps = 30;
videoDuration = 55;

background = [0.055 0.085 0.14];
cyan = [0.22 0.78 0.96];
gold = [1 0.75 0.25];
white = [0.92 0.95 1];

fig = figure('Name', 'AeroPilot | Flight Control System', 'NumberTitle', 'off', 'Color', background, 'Units', 'pixels', 'Position', [50 50 1280 720], 'MenuBar', 'none', 'ToolBar', 'none', 'Resize', 'off');

annotation(fig, 'textbox', [0.025 0.925 0.74 0.06], 'String', 'AEROPILOT | FLIGHT CONTROL SYSTEM', 'Color', white, 'FontSize', 20, 'FontWeight', 'bold', 'EdgeColor', 'none');

annotation(fig, 'textbox', [0.025 0.888 0.70 0.035], 'String', 'MODEL-BASED DESIGN / LONGITUDINAL FLIGHT SIMULATION', 'Color', [0.54 0.68 0.83], 'FontSize', 9, 'EdgeColor', 'none');

eventLabel = annotation(fig, 'textbox', [0.75 0.90 0.23 0.07], 'String', 'FLIGHT REPLAY', 'Color', cyan, 'FontSize', 13, 'FontWeight', 'bold', 'EdgeColor', 'none', 'HorizontalAlignment', 'right');

scene = uipanel(fig, 'Position', [0.025 0.355 0.70 0.525], 'BackgroundColor', [0.49 0.70 0.86], 'BorderType', 'none');

ax = axes('Parent', scene, 'Position', [0 0 1 1]);
hold(ax, 'on');

% Paysage

[groundX, groundY] = meshgrid(linspace(-9000, max(x)+9000, 330), linspace(-9000, 9000, 230));

groundZ = 140 + 65*sin(groundX/1100).*cos(groundY/1800) + 45*cos(groundX/700 + groundY/950) + 25*sin(groundY/420);

groundZ = groundZ + 340*exp(-((groundY-3800-550*sin(groundX/2500))/1300).^2) + 220*exp(-((groundY+3900)/1600).^2);

shade = (groundZ-min(groundZ(:))) / (max(groundZ(:))-min(groundZ(:)));

texture = 0.035*sin(groundX/170).*cos(groundY/210) + 0.018*cos(groundX/90+groundY/125);

terrainColor = cat(3, 0.18+0.28*shade+texture, 0.32+0.22*shade+texture, 0.16+0.23*shade+texture);
terrainColor = max(0, min(1, terrainColor));

surf(ax, groundX, groundY, groundZ, terrainColor, 'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'AmbientStrength', 0.75, 'DiffuseStrength', 0.45);

[aircraft, elevator3D] = createAircraft3D(ax);

daspect(ax, [1 1 1]);

xlim(ax, [-9000 max(x)+9000]);
ylim(ax, [-9000 9000]);
zlim(ax, [0 max(z)+1500]);

axis(ax, 'vis3d');
axis(ax, 'off');

camproj(ax, 'perspective');
camup(ax, [0 0 1]);
camva(ax, 25);

campos(ax, [x(1)+22 y(1)-43 z(1)+4]);
camtarget(ax, [x(1) y(1) z(1)]);

light('Parent', ax, 'Position', [1 -1 2], 'Style', 'infinite');
light('Parent', ax, 'Position', [-1 1 0.5], 'Style', 'infinite', 'Color', [0.35 0.39 0.45]);

lighting(ax, 'gouraud');

% Instruments

info = axes('Parent', fig, 'Position', [0.75 0.085 0.23 0.785], 'Color', background, 'XLim', [0 1], 'YLim', [0 1]);

axis(info, 'off');

labels = {'ALTITUDE', 'TARGET ALTITUDE', 'TRACKING ERROR', 'PITCH ANGLE', 'ELEVATOR ANGLE', 'SIMULATION TIME', 'AUTOPILOT MODE'};

values = gobjects(numel(labels), 1);

for i = 1:numel(labels)

    p = 0.97 - (i-1)*0.137;

    text(info, 0.04, p, labels{i}, 'Color', [0.56 0.67 0.81], 'FontSize', 10);

    values(i) = text(info, 0.04, p-0.055, '--', 'Color', white, 'FontSize', 17, 'FontWeight', 'bold', 'Interpreter', 'none');

end

modeNames = {'STANDBY', 'PITCH HOLD', 'ALT CAPTURE', 'ALT HOLD', 'DEGRADED'};

modeColors = [0.6 0.65 0.7;
              0.2 0.6 1;
              1 0.65 0.2;
              0.2 0.85 0.45;
              1 0.25 0.25];

% Suivi de l'altitude

graph = axes('Parent', fig, 'Position', [0.075 0.085 0.64 0.205], 'Color', [0.08 0.12 0.19], 'XColor', white, 'YColor', white);

hold(graph, 'on');

actualLine = plot(graph, t(1), z(1), 'Color', cyan, 'LineWidth', 2.2);
targetLine = stairs(graph, t, targetAltitudeData, '--', 'Color', gold, 'LineWidth', 1.5);

cursor = xline(graph, t(1), 'Color', white, 'LineWidth', 1.2);

legend(graph, [actualLine targetLine], {'Actual', 'Target'}, 'TextColor', white, 'Color', background, 'Location', 'best');

title(graph, 'ALTITUDE TRACKING', 'Color', white);

xlabel(graph, 'Time (s)');
ylabel(graph, 'Altitude (m)');

grid(graph, 'on');

xlim(graph, [t(1) t(end)]);

altitudeLimits = [min([z; targetAltitudeData]) max([z; targetAltitudeData])];
ylim(graph, altitudeLimits + [-25 25]);

xline(graph, 135, ':', 'FAULT', 'Color', [1 0.35 0.35], 'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');
xline(graph, 155, ':', 'RESTORE', 'Color', [0.35 0.85 0.55], 'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');

% Animation et enregistrement

if exportVideo

    frameTime = linspace(t(1), t(end), round(fps*videoDuration));

    writer = VideoWriter(fullfile(tempdir, 'AeroPilot_Demo.mp4'), 'MPEG-4');

    writer.FrameRate = fps;
    writer.Quality = 95;

    open(writer);

    videoCleanup = onCleanup(@() close(writer));

else

    frameTime = linspace(t(1), t(end), 650);

end

frameIndices = round(interp1(t, 1:numel(t), frameTime, 'nearest'));

for frame = 1:numel(frameIndices)

    if ~isgraphics(fig) || ~isgraphics(aircraft)
        break;
    end

    k = frameIndices(frame);

    theta = pitchAngleData(k);

    T = [cos(theta), 0, -sin(theta), x(k);
         0,          1,  0,          y(k);
         sin(theta), 0,  cos(theta), z(k);
         0,          0,  0,          1];

    aircraft.Matrix = T;

    % Convention graphique : braquage positif vers le haut.
    elevator3D.Matrix = makehgtform('translate', [-8.2 0 0.65]) * makehgtform('yrotate', elevatorAngleData(k));

    fraction = (t(k)-t(1)) / (t(end)-t(1));

    cameraAngle = deg2rad(63 + 42*sin(2*pi*fraction-pi/2));
    distance = 48;

    offset = [distance*cos(cameraAngle), -distance*sin(cameraAngle), 5+3*sin(pi*fraction)];

    position = [x(k) y(k) z(k)];

    campos(ax, position + offset);
    camtarget(ax, position);

    values(1).String = sprintf('%.1f m', z(k));
    values(2).String = sprintf('%.1f m', targetAltitudeData(k));
    values(3).String = sprintf('%+.1f m', targetAltitudeData(k)-z(k));
    values(4).String = sprintf('%+.2f%c', rad2deg(theta), char(176));
    values(5).String = sprintf('%+.2f%c', rad2deg(elevatorAngleData(k)), char(176));
    values(6).String = sprintf('%.1f s', t(k));

    currentMode = flightModeData(k);

    if ismember(currentMode, 0:4)

        values(7).String = modeNames{currentMode+1};
        values(7).Color = modeColors(currentMode+1, :);

    else

        values(7).String = 'UNKNOWN';
        values(7).Color = white;

    end

    if currentMode == 4

        eventLabel.String = 'DEGRADED MODE';
        eventLabel.Color = [1 0.35 0.35];

    elseif t(k) >= 135 && t(k) < 155

        eventLabel.String = 'FAULT INJECTED';
        eventLabel.Color = [1 0.65 0.2];

    elseif t(k) >= 155 && t(k) < 165

        eventLabel.String = 'SENSOR RESTORED';
        eventLabel.Color = [0.35 0.85 0.55];

    elseif currentMode == 0

        eventLabel.String = 'AUTOPILOT STANDBY';
        eventLabel.Color = white;

    elseif currentMode == 3

        eventLabel.String = 'ALTITUDE HOLD';
        eventLabel.Color = [0.35 0.85 0.55];

    else

        eventLabel.String = 'FLIGHT REPLAY';
        eventLabel.Color = cyan;

    end

    actualLine.XData = t(1:k);
    actualLine.YData = z(1:k);

    cursor.Value = t(k);

    drawnow;

    if exportVideo

        if ~isgraphics(fig)
            break;
        end

        writeVideo(writer, getframe(fig));

    else

        pause(0.015);

    end

end

if exportVideo

    clear videoCleanup
    fprintf('Video enregistree.\n');

end


% Fonctions utilisees pour le scenario et la generation graphique

function result = simulateDemo(model, stopTime, altitudeProfile, apProfile, altProfile, faultProfile)

    source = get_param(model, 'FileName');

    assert(isfile(source), 'Sauvegarder le modele avant la simulation.');

    tempFolder = tempname;
    mkdir(tempFolder);

    [~, token] = fileparts(tempFolder);

    demo = matlab.lang.makeValidName(['AeroPilotDemo_' token]);
    demo = demo(1:min(length(demo), namelengthmax));

    target = fullfile(tempFolder, [demo '.slx']);

    copyfile(source, target);

    cleanup = onCleanup(@() removeDemo(demo, tempFolder));

    load_system(target);
    load_system('simulink');

    set_param(demo, 'SimulationMode', 'normal');
    set_param([demo '/FlightController'], 'SimulationMode', 'Normal');

    altRef = findSource(demo, {'AltitudeReference'});
    ap = findSource(demo, {'APEnableStep', 'APCommand', 'AP_Enable'});
    alt = findSource(demo, {'ALT_Enable', 'ALTCommand', 'ALTEnableStep'});

    setSource(altRef, 'demoAltitudeProfile');
    setSource(ap, 'demoAPProfile');
    setSource(alt, 'demoALTProfile');

    inp = Simulink.SimulationInput(demo);

    inp = inp.setModelParameter('StopTime', num2str(stopTime));

    inp = inp.setVariable('demoAltitudeProfile', altitudeProfile);
    inp = inp.setVariable('demoAPProfile', apProfile);
    inp = inp.setVariable('demoALTProfile', altProfile);

    externalFault = [demo '/FaultCommand'];
    sensor = [demo '/Sensors'];

    if getSimulinkBlockHandle(externalFault) ~= -1

        setSource(externalFault, 'demoFaultProfile');

        inp = inp.setVariable('demoFaultProfile', faultProfile);

    else

        startBlock = findSource(sensor, {'FaultStart', 'Fault_Start'});
        endBlock = findSource(sensor, {'FaultEnd', 'Fault_End'});

        assert(strcmp(get_param(startBlock, 'BlockType'), 'Step') && strcmp(get_param(endBlock, 'BlockType'), 'Step'));

        set_param(startBlock, 'Time', '135', 'Before', '0', 'After', '1', 'SampleTime', '0.02');
        set_param(endBlock, 'Time', '155', 'Before', '0', 'After', '1', 'SampleTime', '0.02');

    end

    result = sim(inp);

end


function path = findSource(parent, names)

    for i = 1:numel(names)

        path = [parent '/' names{i}];

        if getSimulinkBlockHandle(path) ~= -1
            return;
        end

    end

    error('Bloc introuvable dans %s : %s', parent, strjoin(names, ', '));

end


function setSource(path, variableName)

    type = get_param(path, 'BlockType');

    assert(any(strcmp(type, {'Step', 'Constant', 'FromWorkspace'})), 'Type de bloc inattendu.');

    if ~strcmp(type, 'FromWorkspace')

        parent = get_param(path, 'Parent');
        name = get_param(path, 'Name');

        matches = find_system(parent, 'LookUnderMasks', 'all', 'Name', name);

        assert(numel(matches) == 1 && strcmp(matches{1}, path));

        replace_block(parent, 'Name', name, 'simulink/Sources/From Workspace', 'noprompt');

    end

    set_param(path, 'VariableName', variableName, 'Interpolate', 'off', 'SampleTime', '0.02', 'OutputAfterFinalValue', 'Holding final value');

end


function removeDemo(demo, folder)

    if bdIsLoaded(demo)
        close_system(demo, 0);
    end

    if isfolder(folder)

        try
            rmdir(folder, 's');
        catch
            warning('Le dossier temporaire n a pas pu etre supprime.');
        end

    end

end


function [aircraft, elevator] = createAircraft3D(ax)

    aircraft = hgtransform('Parent', ax);
    elevator = hgtransform('Parent', aircraft);

    white = [0.91 0.94 0.97];
    navy = [0.07 0.19 0.36];
    metal = [0.55 0.61 0.67];
    dark = [0.04 0.07 0.10];

    xs = [-11 -10.5 -9 -7 -4 0 4 7 9 10 11];
    rs = [0.02 0.25 0.65 1 1.15 1.2 1.2 1.12 0.85 0.55 0.02];

    xx = linspace(-11, 11, 150);
    rr = interp1(xs, rs, xx, 'pchip');

    body(aircraft, xx, rr, 0, 0, white);

    for side = [-1 1]

        wing(aircraft, side*[0.8 3 7 10], [3.1 2.4 -0.5 -2.1], [6.4 4.9 2.6 1.2], [-0.3 -0.2 0.1 0.5], white, false);

        wing(aircraft, side*[0.6 2 4.2], [-6.1 -6.6 -7.4], [2.1 1.6 0.8], [0.65 0.65 0.65], white, false);

        wing(elevator, side*[0.6 2 4.2], [0 0 0], [1.25 1.05 0.55], [0 0 0], navy, false);

        body(aircraft, [1.5 1.4 0.9 -1.2 -2.3 -2.8], [0.65 0.77 0.8 0.78 0.62 0.38], side*4.1, -1.15, white);

        body(aircraft, [1.51 1.25 1.1], [0.60 0.58 0.15], side*4.1, -1.15, dark);

        body(aircraft, [-2.7 -3.1 -3.2], [0.4 0.36 0.2], side*4.1, -1.15, metal);

        for xpos = -6:0.65:6.5

            r = interp1(xs, rs, xpos, 'pchip');
            ypos = side*sqrt(r^2-0.35^2);

            [X, Y, Z] = ellipsoid(xpos, ypos, 0.35, 0.17, 0.035, 0.13, 16);

            surface('Parent', aircraft, 'XData', X, 'YData', Y, 'ZData', Z, 'FaceColor', dark, 'EdgeColor', 'none');

        end

        [X, Y, Z] = ellipsoid(8.7, side*0.52, 0.55, 0.55, 0.27, 0.23, 24);

        surface('Parent', aircraft, 'XData', X, 'YData', Y, 'ZData', Z, 'FaceColor', dark, 'EdgeColor', 'none');

    end

    wing(aircraft, [0.8 2.8 4.5], [-5.9 -7.2 -8.5], [4.1 2.7 1.4], [0 0 0], navy, true);

    elevator.Matrix = makehgtform('translate', [-8.2 0 0.65]);

end


function body(parent, x, r, yc, zc, color)

    a = linspace(0, 2*pi, 64);

    X = x(:)*ones(size(a));
    Y = r(:)*cos(a) + yc;
    Z = r(:)*sin(a) + zc;

    surface('Parent', parent, 'XData', X, 'YData', Y, 'ZData', Z, 'FaceColor', color, 'EdgeColor', 'none', 'FaceLighting', 'gouraud');

end


function wing(parent, span, leadingEdge, chord, height, color, vertical)

    u = linspace(0, 1, 50);

    profile = 0.065*max(0, sin(pi*u)).^0.65;

    X = leadingEdge(:) - chord(:)*u;
    Y = span(:)*ones(size(u));

    for s = [-1 1]

        Z = height(:) + s*chord(:)*profile;

        if vertical

            Yplot = Z;
            Zplot = Y;

        else

            Yplot = Y;
            Zplot = Z;

        end

        surface('Parent', parent, 'XData', X, 'YData', Yplot, 'ZData', Zplot, 'FaceColor', color, 'EdgeColor', 'none', 'FaceLighting', 'gouraud');

    end

end
