function [tf, results] = accuracy()
%ACCURACY  Cross-check toolbox conversions against MATLAB core geodesy.
%   [TF, RESULTS] = ACCURACY() compares all 12 core coordinate conversions
%   with reference values produced by the MATLAB core geodesy functions in
%   toolbox/shared/geodesy. TF is true only when every relative error is
%   below TOL = 1e-6 (i.e. accuracy better than 99.9999%). RESULTS is a
%   12x1 struct array with fields NAME and PASSED.
%
%   ACCURACY() with no output still prints the per-check summary and raises
%   an error when any comparison fails, so it can be called directly from CI.
%
%   No Mapping Toolbox license is required: the WGS84 spheroid is built from
%   oblateSpheroid, which ships with core MATLAB.
%
%   See also TEST, TEST_ANGLE, TEST_REGRESSION.

    % Resolve paths from this file, never from the current working folder.
    here = fileparts(mfilename('fullpath'));
    addpath(genpath(fileparts(here)));   % toolbox root + module subfolders
    addpath(here);              % test helpers

    if exist('oblateSpheroid', 'file') ~= 2 || exist('geodetic2ecef', 'file') ~= 2
        error('accuracy: MATLAB core geodesy references unavailable (need oblateSpheroid and toolbox/shared/geodesy)');
    end

    % WGS84 reference spheroid (meters), core MATLAB - no Mapping Toolbox.
    wgs84 = oblateSpheroid;
    wgs84.SemimajorAxis = 6378137;
    wgs84.InverseFlattening = 298.257223563;

    % Reference point (origin of the local frame).
    lat0 = 31.67749919;
    lon0 = 116.75590625;
    alt0 = 72.4121;

    % Target point.
    latz = 31.635400994;
    lonz = 116.701204066;
    altz = 464.799;

    %% ===== MATLAB core geodesy reference values =====
    [x0, y0, z0] = geodetic2ecef(wgs84, latz, lonz, altz, 'degrees');
    [e0, n0, u0] = geodetic2enu(latz, lonz, altz, lat0, lon0, alt0, wgs84, 'degrees');
    [az0, el0, rs0] = geodetic2aer(latz, lonz, altz, lat0, lon0, alt0, wgs84, 'degrees');
    [lat00, lon00, alt00] = ecef2geodetic(wgs84, x0, y0, z0, 'degrees');
    [lat01, lon01, alt01] = enu2geodetic(e0, n0, u0, lat0, lon0, alt0, wgs84, 'degrees');
    [lat02, lon02, alt02] = aer2geodetic(az0, el0, rs0, lat0, lon0, alt0, wgs84, 'degrees');
    [e01, n01, u01] = ecef2enu(x0, y0, z0, lat0, lon0, alt0, wgs84, 'degrees');
    [e02, n02, u02] = aer2enu(az0, el0, rs0, 'degrees');
    [x01, y01, z01] = enu2ecef(e0, n0, u0, lat0, lon0, alt0, wgs84, 'degrees');
    [x02, y02, z02] = aer2ecef(az0, el0, rs0, lat0, lon0, alt0, wgs84, 'degrees');
    [az01, el01, rs01] = enu2aer(e0, n0, u0, 'degrees');
    [az02, el02, rs02] = ecef2aer(x0, y0, z0, lat0, lon0, alt0, wgs84, 'degrees');

    %% ===== Toolbox values =====
    ecef = cgeodetic2ecef(latz, lonz, altz);
    enu = cgeodetic2enu(latz, lonz, altz, lat0, lon0, alt0);
    aer = cgeodetic2aer(latz, lonz, altz, lat0, lon0, alt0);
    lla = cecef2geodetic(x0, y0, z0);
    lla1 = cenu2geodetic(e0, n0, u0, lat0, lon0, alt0);
    lla2 = caer2geodetic(az0, el0, rs0, lat0, lon0, alt0);
    enu1 = cecef2enu(x0, y0, z0, lat0, lon0, alt0);
    enu2 = caer2enu(az0, el0, rs0);
    ecef1 = cenu2ecef(e0, n0, u0, lat0, lon0, alt0);
    ecef2 = caer2ecef(az0, el0, rs0, lat0, lon0, alt0);
    aer1 = cenu2aer(e0, n0, u0);
    aer2 = cecef2aer(x0, y0, z0, lat0, lon0, alt0);

    %% ===== Asserting comparisons =====
    % Each helper displays the relative error and returns a boolean that is
    % true only when every element is within TOL. The boolean is collected
    % here instead of being discarded, so a regression can no longer pass
    % silently.
    names = { ...
        'geodetic2ecef', 'enu2ecef',      'aer2ecef', ...
        'ecef2geodetic', 'enu2geodetic',  'aer2geodetic', ...
        'geodetic2enu',  'ecef2enu',      'aer2enu', ...
        'geodetic2aer',  'enu2aer',       'ecef2aer' ...
    };
    passed = false(1, 12);

    fprintf('geodetic2ecef() error rates:\n');
    passed(1) = test([x0, y0, z0], ecef);
    fprintf('enu2ecef() error rates:\n');
    passed(2) = test([x01, y01, z01], ecef1);
    fprintf('aer2ecef() error rates:\n');
    passed(3) = test([x02, y02, z02], ecef2);
    fprintf('ecef2geodetic() error rates:\n');
    passed(4) = test([lat00, lon00, alt00], lla);
    fprintf('enu2geodetic() error rates:\n');
    passed(5) = test([lat01, lon01, alt01], lla1);
    fprintf('aer2geodetic() error rates:\n');
    passed(6) = test([lat02, lon02, alt02], lla2);
    fprintf('geodetic2enu() error rates:\n');
    passed(7) = test([e0, n0, u0], enu);
    fprintf('ecef2enu() error rates:\n');
    passed(8) = test([e01, n01, u01], enu1);
    fprintf('aer2enu() error rates:\n');
    passed(9) = test([e02, n02, u02], enu2);
    fprintf('geodetic2aer() error rates:\n');
    passed(10) = test_angle([az0, el0, rs0], aer);
    fprintf('enu2aer() error rates:\n');
    passed(11) = test_angle([az01, el01, rs01], aer1);
    fprintf('ecef2aer() error rates:\n');
    passed(12) = test_angle([az02, el02, rs02], aer2);

    tf = all(passed);
    results = struct('name', names(:), 'passed', num2cell(passed(:)));

    fprintf('\nACCURACY: %d/%d comparisons passed (relative tolerance 1e-6)\n', ...
        sum(passed), numel(passed));
    if ~tf
        failed = names(~passed);
        error('accuracy: %d comparison(s) exceeded tolerance: %s', ...
            numel(failed), strjoin(failed, ', '));
    end
    disp('ALL ACCURACY COMPARISONS PASSED');
end
