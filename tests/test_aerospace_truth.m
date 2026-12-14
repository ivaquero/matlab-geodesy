function results = test_aerospace_truth()
%TEST_AEROSPACE_TRUTH External ground truth for the reconstructed aerospace functions.
%   [RESULTS] = TEST_AEROSPACE_TRUTH() checks the nine STATUS: RECONSTRUCTED
%   functions against benchmarks that do NOT call any reconstructed function
%   or its helper chain:
%     * analytic cardinal-direction angles (unedv2euler),
%     * exact rotation matrices at cardinal angles (rlaunch2vel, renu2rfc),
%     * Mapping Toolbox enu2aer / geodetic2ecef reference values,
%     * independently constructed rotation matrices from first principles.
%
%   This closes the gap left by round-trip-only checks: a pair of mutually
%   consistent but equally wrong implementations can no longer pass.
%
%   See also TEST_REGRESSION, ACCURACY.

    results = struct('name', {}, 'passed', {});

    tolAngle = 1e-9;    % degrees
    tolRad   = 1e-12;   % radians
    tolCoord = 1e-3;    % meters (ECEF-scale outputs)
    tolMat   = 1e-12;   % rotation matrix elements

    %% 1) unedv2euler: analytic heading / flight-path / zero bank
    % Geodesy convention: yaw = atan2(East, North) clockwise from north,
    % pitch = atan2(Up, hypot(East, North)), roll unobservable -> 0.
    % NOTE: MATLAB returns only the first output unless all three are requested.
    [uRoll, uPitch, uYaw] = unedv2euler([0; 10; 0]);
    results = add(results, 'truth unedv2euler north', near([uRoll uPitch uYaw], [0 0 0], tolAngle));
    [uRoll, uPitch, uYaw] = unedv2euler([10; 0; 0]);
    results = add(results, 'truth unedv2euler east',  near([uRoll uPitch uYaw], [0 0 90], tolAngle));
    [uRoll, uPitch, uYaw] = unedv2euler([0; 0; 10]);
    results = add(results, 'truth unedv2euler up',    near([uRoll uPitch uYaw], [0 90 0], tolAngle));
    [uRoll, uPitch, uYaw] = unedv2euler([10; 10; 0]);
    results = add(results, 'truth unedv2euler NE',    near([uRoll uPitch uYaw], [0 0 45], tolAngle));
    [uRoll, uPitch, uYaw] = unedv2euler([0; 10; 10]);
    results = add(results, 'truth unedv2euler N+up',  near([uRoll uPitch uYaw], [0 45 0], tolAngle));
    [uRoll, uPitch, uYaw] = unedv2euler([10; 0; 0], 'angleUnit', 'radians');
    results = add(results, 'truth unedv2euler radians', near([uRoll uPitch uYaw], [0 0 pi/2], tolRad));

    %% 2) rlaunch2vel: exact rotation matrices at cardinal angles
    c45 = sqrt(2)/2;
    R_id  = eye(3);
    R_yaw = [0 -1 0; 1 0 0; 0 0 1];                     % Rz(-90 deg)
    R_pit = [c45 0 c45; 0 1 0; -c45 0 c45];             % Ry(-45 deg)
    R_rol = [1 0 0; 0 0 -1; 0 1 0];                     % Rx(-90 deg)
    results = add(results, 'truth rlaunch2vel identity',  near(rlaunch2vel(0, 0, 0), R_id, tolMat));
    results = add(results, 'truth rlaunch2vel yaw 90',    near(rlaunch2vel(0, 0, 90), R_yaw, tolMat));
    results = add(results, 'truth rlaunch2vel pitch 45',  near(rlaunch2vel(0, 45, 0), R_pit, tolMat));
    results = add(results, 'truth rlaunch2vel roll 90',   near(rlaunch2vel(90, 0, 0), R_rol, tolMat));

    %% 3) renu2rfc: exact boresight matrices at cardinal angles
    results = add(results, 'truth renu2rfc bore north',   near(renu2rfc(0, 0), [-1 0 0; 0 0 1; 0 1 0], tolMat));
    results = add(results, 'truth renu2rfc bore east',    near(renu2rfc(90, 0), [0 1 0; 0 0 1; 1 0 0], tolMat));
    results = add(results, 'truth renu2rfc bore zenith',  near(renu2rfc(0, 90), [-1 0 0; 0 -1 0; 0 0 1], tolMat));

    %% 4) cant2platform / cplatform2ant vs MATLAB core enu2aer
    los = [45, 10, 1000];
    [azTrue, elTrue, rsTrue] = enu2aer(3, 4, 0, 'degrees');
    truthSph = [azTrue elTrue rsTrue];
    p = cant2platform([3; 4; 0], los(1), los(2), los(3));
    results = add(results, 'truth cant2platform = core enu2aer', near(p, truthSph, tolAngle));
    p2 = cplatform2ant([3; 4; 0], los(1), los(2), los(3));
    results = add(results, 'truth cplatform2ant = core enu2aer', near(p2, truthSph, tolAngle));

    %% 5) cant2rfc / crfc2ant: independent RFC matrix + core enu2aer
    % R_ref is the analytic ENU -> boresight matrix at az0=0, elev0=0.
    R_ref = [-1 0 0; 0 0 1; 0 1 0];
    rfcRef = R_ref * [3; 4; 5];                          % = [-3; 5; 4]
    [azF, elF, rsF] = enu2aer(rfcRef(1), rfcRef(2), rfcRef(3), 'degrees');
    f = cant2rfc([3; 4; 5], 0, 0, 1000);
    results = add(results, 'truth cant2rfc = independent R + core enu2aer', near(f, [azF elF rsF], tolAngle));
    a = crfc2ant(rfcRef, 0, 0, 1000);
    [azA, elA, rsA] = enu2aer(3, 4, 5, 'degrees');
    results = add(results, 'truth crfc2ant = independent R + core enu2aer', near(a, [azA elA rsA], tolAngle));

    %% 6) claunch2body / claunch2vel / cvel2launch
    % Independent ECEF origin from MATLAB core + independent rotation matrix.
    lat0 = 31.6775; lon0 = 116.7559; alt0 = 72.4;
    launch = [120; -340; 55];
    vLaunch = [800; 1500; 200];
    % Ellipsoid object form is stable across releases; the numeric [a, ecc]
    % shorthand is rejected in newer releases (R2026b). oblateSpheroid ships
    % with base MATLAB and needs no Mapping Toolbox license.
    sphWgs = oblateSpheroid;
    sphWgs.SemimajorAxis = 6378137;
    sphWgs.InverseFlattening = 298.257223563;
    [exRef, eyRef, ezRef] = geodetic2ecef(sphWgs, lat0, lon0, alt0, 'degrees');
    ecefRef = [exRef; eyRef; ezRef];
    % Analytic attitude from the velocity vector (no call to unedv2euler).
    yawRef   = atan2(vLaunch(1), vLaunch(2));
    pitchRef = atan2(vLaunch(3), hypot(vLaunch(1), vLaunch(2)));
    R_launch = rotx(-0) * roty(-pitchRef) * rotz(-yawRef);
    pRef = R_launch * (launch + ecefRef(:));

    bodyTruth = claunch2body(launch, vLaunch, lat0, lon0, alt0);
    results = add(results, 'truth claunch2body vs independent ECEF+R', near(bodyTruth, pRef, tolCoord));

    velTruth = claunch2vel(launch, vLaunch, [0; 0; 0], [0; 0; 0], lat0, lon0, alt0);
    results = add(results, 'truth claunch2vel vs independent ECEF+R', near(velTruth, pRef, tolCoord));

    launchTruth = cvel2launch(pRef, vLaunch, lat0, lon0, alt0);
    results = add(results, 'truth cvel2launch vs independent launch', near(launchTruth, launch, tolCoord));

end

function ok = near(actual, expected, tol)
    ok = all(isfinite(actual(:))) && all(isfinite(expected(:))) && ...
         max(max(abs(actual - expected))) < tol;
end

function results = add(results, name, passed)
    results(end + 1) = struct('name', name, 'passed', logical(passed)); %#ok<AGROW>
end

% Independent rotation primitives (mathematical definitions, not toolbox calls).
function R = rotx(t)
    co = cos(t); si = sin(t);
    R = [1 0 0; 0 co si; 0 -si co];
end

function R = roty(t)
    co = cos(t); si = sin(t);
    R = [co 0 -si; 0 1 0; si 0 co];
end

function R = rotz(t)
    co = cos(t); si = sin(t);
    R = [co si 0; -si co 0; 0 0 1];
end
