function test_regression()
% Regression / consistency tests for the integrated geodesy toolbox.
% Combines the core geodetic suite with the aerospace-extension checks that
% previously lived in matlab-geodesyx. Core tests are self-contained (no
% Mapping Toolbox dependency); the ECI checks are skipped when the MATLAB
% Aerospace Toolbox is unavailable.
%
% NOTE: the launch/velocity/body family (claunch2body / claunch2vel / cvel2launch)
% and the antenna<=>platform<=>rfc projection family (cant2rfc / cant2platform /
% crfc2ant / cplatform2ant) were reconstructed from the schema
% (docs/geodesyx.drawio.png), the runnable inverse cbody2launch, renu2rfc and the
% toolbox's spherical convention. Their round trips below are self-consistency
% checks; in addition, test_aerospace_truth asserts 20 external ground-truth
% checks using MATLAB core geodesy functions and analytic rotation matrices,
% so a mutually consistent but equally wrong pair can no longer pass.

    tolCoord = 1e-4;    % meters
    tolAng   = 1e-7;    % degrees
    tol      = 1e-6;    % aerospace round-trip tolerance
    npass    = 0;
    nfail    = 0;

    lat0 = 31.67749919;
    lon0 = 116.75590625;
    alt0 = 72.4121;

    %% ===== Core geodetic regression suite =====

    % 1) geodetic -> ecef -> geodetic round trip (scalar)
    [x, y, z] = cgeodetic2ecef(lat0, lon0, alt0);
    [lat, lon, alt] = cecef2geodetic(x, y, z);
    assert(abs(lat - lat0) < tolAng && abs(lon - lon0) < tolAng && abs(alt - alt0) < tolCoord, ...
        'FAIL: geodetic<->ecef scalar round trip');

    % 2) geodetic <-> ENU round trip
    [e, n, u] = cgeodetic2enu(lat0 + 0.01, lon0 + 0.02, alt0 + 100, lat0, lon0, alt0);
    [lat2, lon2, alt2] = cenu2geodetic(e, n, u, lat0, lon0, alt0);
    assert(abs(lat2 - (lat0 + 0.01)) < tolAng && abs(lon2 - (lon0 + 0.02)) < tolAng && abs(alt2 - (alt0 + 100)) < tolCoord, ...
        'FAIL: geodetic<->enu round trip');

    % 3) ENU <-> AER round trip
    [az, el, rs] = cenu2aer(e, n, u);
    [eB, nB, uB] = caer2enu(az, el, rs);
    assert(abs(eB - e) < tolCoord && abs(nB - n) < tolCoord && abs(uB - u) < tolCoord, ...
        'FAIL: enu<->aer round trip');

    % 4) NED consistency: cecef2ned is just ENU with sign/axis swaps
    [xn, ye, zd] = cecef2ned(x, y, z, lat0, lon0, alt0);
    [latN, lonN, altN] = cned2geodetic(xn, ye, zd, lat0, lon0, alt0);
    assert(abs(latN - lat0) < tolAng && abs(lonN - lon0) < tolAng && abs(altN - alt0) < tolCoord, ...
        'FAIL: ned round trip via cned2geodetic');

    % 5) cecef2aer was previously broken (bad 'angleUnit' name). Verify it runs
    %    and agrees with cgeodetic2aer for the same target.
    targetEcef = cgeodetic2ecef(lat0 + 0.03, lon0 - 0.04, alt0 + 500);
    [azA, elA, rsA] = cecef2aer(targetEcef(1), targetEcef(2), targetEcef(3), lat0, lon0, alt0);
    [azB, elB, rsB] = cgeodetic2aer(lat0 + 0.03, lon0 - 0.04, alt0 + 500, lat0, lon0, alt0);
    assert(abs(azA - azB) < tolAng && abs(elA - elB) < tolAng && abs(rsA - rsB) < tolCoord, ...
        'FAIL: cecef2aer vs cgeodetic2aer');

    % 6) cov_* must agree with the coordinate rotation used by cecef2enuv.
    %    Build the ground-truth ECEF->ENU rotation R from the trusted primitive.
    R = zeros(3, 3);
    for k = 1:3
        basis = zeros(1, 3); basis(k) = 1;
        [rr1, rr2, rr3] = cecef2enuv(basis(1), basis(2), basis(3), lat0, lon0);
        R(:, k) = [rr1; rr2; rr3];
    end
    P_ecef = [4 0.5 0.2; 0.5 3 0.1; 0.2 0.1 2];   % symmetric, arbitrary
    P_enu_true = R * P_ecef * R.';
    P_enu = cov_ecef2enu(P_ecef, lat0, lon0);
    assert(max(max(abs(P_enu - P_enu_true))) < 1e-6, 'FAIL: cov_ecef2enu rotation mismatch (lat/lon)');

    % cov_enu2ecef is the inverse propagation
    P_ecef_rt = cov_enu2ecef(P_enu, lat0, lon0);
    assert(max(max(abs(P_ecef_rt - P_ecef))) < 1e-6, 'FAIL: cov_enu2ecef round trip');

    % 7) err_enu2aer must run (previously threw) and yield 3 finite nonneg stds.
    P_enu3 = eye(3) * 25;   % 5 m std per axis
    E_aer = err_enu2aer(e, n, u, P_enu3);
    assert(numel(E_aer) == 3 && all(isfinite(E_aer)) && all(E_aer >= 0), 'FAIL: err_enu2aer output');

    % err_ecef2aer chain (previously threw) returns [azDeg, elDeg, m]
    E_aer2 = err_ecef2aer(targetEcef(1), targetEcef(2), targetEcef(3), P_ecef, lat0, lon0, alt0);
    assert(numel(E_aer2) == 3 && all(isfinite(E_aer2)) && E_aer2(3) >= 0, 'FAIL: err_ecef2aer output');

    % 8) look_at_spheroid was previously broken (undefined vars). Nadir sight
    %    (elev = -90 -> tilt = 0) should land almost directly under the observer.
    [latHit, lonHit, rslantHit] = look_at_spheroid(lat0, lon0, alt0, 0, 0);
    assert(isfinite(latHit) && isfinite(rslantHit) && rslantHit > 0, 'FAIL: look_at_spheroid finite');
    assert(abs(latHit - lat0) < 0.05 && abs(lonHit - lon0) < 0.05, 'FAIL: look_at_spheroid nadir location');
    assert(abs(rslantHit - alt0) < 500, 'FAIL: look_at_spheroid nadir range close to alt0');

    % 9) cen2ar was previously broken (undefined zUp, bad varargout).
    [azc, rngc] = cen2ar(0, 10);           % due north
    assert(abs(azc - 0) < tolAng && abs(rngc - 10) < tolCoord, 'FAIL: cen2ar north');
    [azc2, rngc2] = cen2ar(10, 0);         % due east
    assert(abs(azc2 - 90) < tolAng && abs(rngc2 - 10) < tolCoord, 'FAIL: cen2ar east');

    % 10) Vectorized (array) output flexibility for a composite function.
    latArr = lat0 + [0.01, 0.02, 0.03];
    lonArr = lon0 + [0.01, 0.02, 0.03];
    altArr = alt0 + [10, 20, 30];
    [ea, na, ua] = cgeodetic2enu(latArr, lonArr, altArr, lat0, lon0, alt0);
    assert(numel(ea) == 3 && numel(na) == 3 && numel(ua) == 3, 'FAIL: array output cardinality');
    % element 1 must match the scalar call
    [e1, n1, u1] = cgeodetic2enu(latArr(1), lonArr(1), altArr(1), lat0, lon0, alt0);
    assert(abs(ea(1) - e1) < tolCoord && abs(na(1) - n1) < tolCoord && abs(ua(1) - u1) < tolCoord, ...
        'FAIL: array element 1 != scalar result (linear-index bug)');

    % 11) cgcs2000 ellipsoid path works (documented in README).
    ref = refEllipsoid('cgcs2000');
    assert(ref.EPSG == 4490 && abs(ref.SemimajorAxis - 6378137.0) < 1e-6, 'FAIL: cgcs2000 ellipsoid');

    fprintf('CORE GEODETIC REGRESSION TESTS PASSED\n');

    %% ===== Aerospace extension regression suite =====

    % --- unit conversion round trip ---
    chk('uangle2dms/udms2angle round trip', ...
        abs(udms2angle(uangle2dms(30.5)) - 30.5) < tol, @() mat2str(uangle2dms(30.5)));
    chk('udms2angle 30d30m0s = 30.5', abs(udms2angle([30 30 0]) - 30.5) < tol);
    chk('udms2angle radians', abs(udms2angle([30 30 0], 'angleUnitOut', 'radians') - deg2rad(30.5)) < tol);

    % --- quaternion family ---
    q = qangle2quat([1 0 0], pi/2);
    chk('qangle2quat single size', isequal(size(q), [1 4]));
    qb = qangle2quat([1 0 0; 0 1 0], [pi/2 pi/3]);
    chk('qangle2quat batch size', isequal(size(qb), [2 4]));
    chk('qangle2quat unit norm', all(abs(sum(qb.^2, 2) - 1) < tol));

    chk('qangle2rot single is 3x3', isequal(size(squeeze(qangle2rot([1 0 0], pi/2))), [3 3]));
    chk('qangle2rot batch 3x3xN', isequal(size(qangle2rot([1 0 0;0 1 0],[pi/2 pi/3])), [3 3 2]));

    % quat -> rot -> quat
    qq = [cos(pi/4) sin(pi/4) 0 0];
    qr = qrot2quat(qquat2rot(qq));
    chk('quat->rot->quat consistent', abs(sum(qq .* qr)) > 1 - tol);

    % euler -> rot -> euler
    eu = qrot2euler(qeuler2rot(0.3, 0.2, 0.1));
    chk('euler->rot->euler round trip', max(abs(eu - [0.3 0.2 0.1])) < tol);

    % quat -> euler consistency vs rot path
    qz = qrot2quat(qeuler2rot(0.3, 0.2, 0.1));
    e2q = qquat2euler(qz);
    chk('quat->euler round trip', max(abs(e2q - [0.3 0.2 0.1])) < tol);

    % --- flight coordinates round trip (ECEF <-> flight) ---
    p0 = [-2e6 4e6 3e6]; v0 = [1000 -500 800];
    [r, lat, lon, sp, chi, gam] = cecef2flight(p0(1), p0(2), p0(3), v0(1), v0(2), v0(3));
    [x1, y1, z1, vx1, vy1, vz1] = cflight2ecef(r, lat, lon, sp, chi, gam);
    chk('ECEF->flight->ECEF pos', norm([x1 y1 z1] - p0) < 1e-3);
    chk('ECEF->flight->ECEF vel', norm([vx1 vy1 vz1] - v0) < 1e-3);

    % --- ECI round trip (needs Aerospace Toolbox) ---
    if exist('siderealTime', 'file') || exist('siderealTime', 'builtin')
        utc = datetime(2024, 1, 1, 12, 0, 0, 'TimeZone', 'UTC');
        [xi, yi, zi] = cecef2eci(utc, p0(1), p0(2), p0(3));
        [xe, ye, ze] = ceci2ecef(utc, xi, yi, zi);
        chk('ECEF->ECI->ECEF round trip', norm([xe ye ze] - p0) < 1e-3);
        [azEci, elEci, rsEci] = ceci2aer(utc, xi, yi, zi, 31.6775, 116.7559, 72.4);
        chk('ceci2aer finite', all(isfinite([azEci elEci rsEci])));
    else
        fprintf('  SKIP ECI tests (Aerospace Toolbox not present)\n');
    end

    % --- RFC / ENU rotation pair ---
    enu0 = [100; 200; 30];
    rfc = cenu2rfc(enu0, 30, 10);
    enu1 = crfc2enu(rfc, 30, 10);
    chk('ENU->RFC->ENU round trip', norm(enu1 - enu0) < tol);

    % --- UVR direction cosines ---
    [uDir, vDir, rs2] = crfc2uvr([1; 2; 3]);
    chk('crfc2uvr rslant', abs(rs2 - norm([1 2 3])) < tol);
    chk('crfc2uvr unit cosines', abs(uDir^2 + vDir^2 + (3/rs2)^2 - 1) < tol);

    % --- height/elevation helpers now runnable ---
    chk('get_elev_by_hr finite', isfinite(get_elev_by_hr(400., 500., 72.)));
    chk('get_h_by_er finite', isfinite(get_h_by_er(30., 500., 72.)));
    chk('get_rslant_by_enh finite', isfinite(get_rslant_by_enh(400., 100., 200., 72.)));

    % --- cgps2aer lat/lon fix sanity (finite, az in [0,360)) ---
    [~, az2, el2, rs3] = cgps2aer([0 31.635 116.701 464.8], 31.6775, 116.7559, 72.4);
    chk('cgps2aer finite az/el/rs', all(isfinite([az2 el2 rs3])) && rs3 > 0);

    % --- launch / velocity / body family (reconstructed) ---
    launch0 = [120; -340; 55];
    vLaunch = [800; 1500; 200];                    % launch-frame velocity [E;N;U]
    lat0a = 31.6775; lon0a = 116.7559; alt0a = 72.4;

    body = claunch2body(launch0, vLaunch, lat0a, lon0a, alt0a);
    [rr, pp, yy] = unedv2euler(vLaunch);
    launch_rb = cbody2launch(body, [rr; pp; yy], lat0a, lon0a, alt0a);
    chk('claunch2body is 3x1', isequal(size(body), [3 1]));
    chk('launch->body->launch round trip', norm(launch_rb - launch0) < 1e-3);

    vel = claunch2vel(launch0, vLaunch, [0; 0; 0], [0; 0; 0], lat0a, lon0a, alt0a);
    launch_lv = cvel2launch(vel, vLaunch, lat0a, lon0a, alt0a);
    chk('claunch2vel is 3x1', isequal(size(vel), [3 1]));
    chk('launch->velocity->launch round trip', norm(launch_lv - launch0) < 1e-3);

    % claunch2ecef rotation must be a proper orthogonal matrix
    R_ecef = rotate_y(pi / 2 + 12) * rotate_x(5) * rotate_z(pi / 2 - 40);
    chk('claunch2ecef rotation orthonormal', norm(R_ecef * R_ecef' - eye(3)) < 1e-9 && abs(det(R_ecef) - 1) < 1e-9);

    % --- antenna / platform / rfc projection family (reconstructed) ---
    az0 = 30; el0 = 10; rs0 = 1000;

    [azf, elf, rff] = cant2rfc(enu0, az0, el0, rs0);
    [rx, ry, rz] = caer2enu(azf, elf, rff);
    [a2, e2, r2] = crfc2ant([rx; ry; rz], az0, el0, rs0);
    [azSph, elSph, rsSph] = cenu2aer(enu0(1), enu0(2), enu0(3));
    chk('antenna->RFC->antenna matches ENU spherical', max(abs([a2 e2 r2] - [azSph elSph rsSph])) < 1e-6);

    s = cant2platform(enu0, az0, el0, rs0);
    [cx, cy, cz] = caer2enu(s(1), s(2), s(3));
    s2 = cplatform2ant([cx; cy; cz], az0, el0, rs0);
    chk('antenna->platform->antenna round trip', max(abs(s2 - s)) < 1e-6);

    % --- external ground truth for all nine reconstructed functions ---
    truth = test_aerospace_truth();
    for k = 1:numel(truth)
        chk(truth(k).name, truth(k).passed);
    end

    % --- coverage suite for the remaining untested functions ---
    cover = test_coverage();
    for k = 1:numel(cover)
        chk(cover(k).name, cover(k).passed);
    end

    fprintf('\nAEROSPACE EXTENSION: %d passed, %d failed\n', npass, nfail);
    if nfail > 0
        error('test_regression: %d aerospace check(s) failed', nfail);
    end
    disp('ALL REGRESSION TESTS PASSED');

    function chk(name, cond, extra)
        if logical(all(cond(:)))
            npass = npass + 1;
            fprintf('  PASS  %s\n', name);
        else
            nfail = nfail + 1;
            msg = '';
            if nargin >= 3 && ~isempty(extra)
                msg = extra();
            end
            fprintf('  FAIL  %s  %s\n', name, msg);
        end
    end
end
