function test_regression()
% Regression / consistency tests for the geodesy toolbox.
% These tests are self-contained: they rely only on this toolbox (no
% Mapping Toolbox dependency) and validate round-trips, cross-consistency,
% vectorized (array) outputs, and the specific defects that were fixed.

    tolCoord = 1e-4;    % meters
    tolAng   = 1e-7;    % degrees

    lat0 = 31.67749919;
    lon0 = 116.75590625;
    alt0 = 72.4121;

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

    disp('ALL REGRESSION TESTS PASSED');
end
