function results = test_coverage()
%TEST_COVERAGE Assertion suite for functions not exercised elsewhere.
%   RESULTS = TEST_COVERAGE() covers the NED family, 6-/7-dimensional
%   covariance transforms, quaternion primitives, the normal-radius helper,
%   and the two remaining aerospace entry points. Where possible the reference
%   is a MATLAB core geodesy function (toolbox/shared/geodesy) or an analytic
%   identity, not another toolbox function under test.
%
%   See also TEST_REGRESSION, TEST_AEROSPACE_TRUTH, ACCURACY.

    results = struct('name', {}, 'passed', {});
    tolAng = 1e-9;    % degrees
    tolPos = 1e-3;    % meters
    tolMat = 1e-10;

    lat0 = 31.67749919; lon0 = 116.75590625; alt0 = 72.4121;
    lat = 31.635400994; lon = 116.701204066; alt = 464.799;

    % MATLAB core spheroid: no Mapping Toolbox license required.
    sph = oblateSpheroid;
    sph.SemimajorAxis = 6378137;
    sph.InverseFlattening = 298.257223563;

    %% ===== NED family =====

    % cgeodetic2ned: NED = [North, East, -Up] from core geodetic2enu.
    [eRef, nRef, uRef] = geodetic2enu(lat, lon, alt, lat0, lon0, alt0, sph, 'degrees');
    [nGot, eGot, dGot] = cgeodetic2ned(lat, lon, alt, lat0, lon0, alt0);
    results = add(results, 'cover cgeodetic2ned vs core geodetic2enu', near([nGot eGot dGot], [nRef eRef -uRef], tolPos));

    % cned2ecef: ENU = [East, North, -Down] into core enu2ecef.
    nTest = 1200; eTest = -340; dTest = -55;
    [exRef, eyRef, ezRef] = enu2ecef(eTest, nTest, -dTest, lat0, lon0, alt0, sph, 'degrees');
    [xg, yg, zg] = cned2ecef(nTest, eTest, dTest, lat0, lon0, alt0);
    results = add(results, 'cover cned2ecef vs core enu2ecef', near([xg yg zg], [exRef eyRef ezRef], tolPos));

    % cecef2nedv / cenu2ecefv / cned2ecefv: velocity rotations must preserve
    % magnitude and agree with the ENU rotation under axis permutation.
    vEcef = [1200.5; -830.2; 640.7];
    [uE, uN, uU] = cecef2enuv(vEcef(1), vEcef(2), vEcef(3), lat0, lon0);
    [vN, vE2, vD] = cecef2nedv(vEcef(1), vEcef(2), vEcef(3), lat0, lon0);
    results = add(results, 'cover cecef2nedv = permuted cecef2enuv', near([vN vE2 vD], [uN uE -uU], tolMat));

    [xe2, ye2, ze2] = cenu2ecefv(uE, uN, uU, lat0, lon0);
    results = add(results, 'cover cenu2ecefv preserves velocity norm', ...
        abs(norm([xe2 ye2 ze2]) - norm(vEcef)) < tolMat);
    [xe3, ye3, ze3] = cned2ecefv(vN, vE2, vD, lat0, lon0);
    results = add(results, 'cover cned2ecefv = cenu2ecefv permutation', near([xe3 ye3 ze3], [xe2 ye2 ze2], tolMat));

    % caer2ned / cned2aer: core aer2enu provides the reference direction.
    azT = 137.5; elT = 12.3; rsT = 4321.0;
    [eA, nA, uA] = aer2enu(azT, elT, rsT, 'degrees');
    [nN, eN, dN] = caer2ned(azT, elT, rsT);
    results = add(results, 'cover caer2ned vs core aer2enu', near([nN eN dN], [nA eA -uA], tolPos));

    [azN, elN, rsN] = cned2aer(nN, eN, dN);
    results = add(results, 'cover cned2aer vs core enu2aer', near([azN elN rsN], [azT elT rsT], tolAng));

    %% ===== 6-/7-dimensional covariance transforms =====
    % Independent rotation R (ECEF -> ENU) from MATLAB core enu2ecef.
    % enu2ecef adds the origin, so subtract it to isolate the pure rotation;
    % ecef2enu cannot be used here because it also applies a position offset.
    [ox, oy, oz] = geodetic2ecef(sph, lat0, lon0, alt0, 'degrees');
    origin = [ox; oy; oz];
    R = zeros(3, 3);
    for k = 1:3
        basis = zeros(1, 3); basis(k) = 1;
        [xk, yk, zk] = enu2ecef(basis(1), basis(2), basis(3), lat0, lon0, alt0, sph, 'degrees');
        R(:, k) = [xk; yk; zk] - origin;
    end

    M = covm_enu2ecef(lat0, lon0);
    results = add(results, 'cover covm_enu2ecef orthonormal', ...
        isequal(size(M), [3 3]) && norm(M * M' - eye(3)) < tolMat && abs(det(M) - 1) < tolMat);
    results = add(results, 'cover covm_enu2ecef = core R transpose', near(M, R, 1e-9));

    P6 = [4 .5 .2 .1 0 0; .5 3 .1 0 .2 0; .2 .1 2 0 0 .1; ...
          .1 0 0 5 .3 .1; 0 .2 0 .3 6 .2; 0 0 .1 .1 .2 7];
    T6 = blkdiag(R', R');
    P6ref = T6 * P6 * T6';
    P6got = cov_ecef2enu6(P6, lat0, lon0);
    results = add(results, 'cover cov_ecef2enu6 vs block rotation', near(P6got, P6ref, 1e-7));
    P6back = cov_enu2ecef6(P6got, lat0, lon0);
    results = add(results, 'cover cov_enu2ecef6 round trip', near(P6back, P6, 1e-7));

    P7 = eye(7) * 2; P7(1, 2) = 0.3; P7(2, 1) = 0.3; P7(6, 7) = 0.4; P7(7, 6) = 0.4;
    T7 = blkdiag(R', R', 1);
    P7ref = T7 * P7 * T7';
    P7got = cov_ecef2enu7(P7, lat0, lon0);
    results = add(results, 'cover cov_ecef2enu7 vs block rotation', near(P7got, P7ref, 1e-7));
    P7back = cov_enu2ecef7(P7got, lat0, lon0);
    results = add(results, 'cover cov_enu2ecef7 round trip', near(P7back, P7, 1e-7));

    %% ===== quaternion primitives =====
    qc = quat_conj([1 2 3 4]);
    results = add(results, 'cover quat_conj exact', near(qc, [1 -2 -3 -4], 1e-12));
    qn = [0.5 0.5 0.5 0.5];
    qid = quat_prod(qn, quat_conj(qn));
    results = add(results, 'cover quat_prod(q, conj(q)) = norm^2', near(qid, [1 0 0 0], 1e-12));
    qp = quat_prod([1 0 0 0], [0.3 0.4 0.5 0.6]);
    results = add(results, 'cover quat_prod identity left', near(qp, [0.3 0.4 0.5 0.6], 1e-12));

    %% ===== normal radius (analytic at equator and pole) =====
    aW = 6378137; bW = aW * (1 - 1 / 298.257223563);
    refW = refEllipsoid('wgs84', 'm');
    rnEq = get_normal_radius(0);
    rnPol = get_normal_radius(pi / 2);
    results = add(results, 'cover get_normal_radius equator', abs(rnEq - refW.SemimajorAxis) < 1e-6);
    results = add(results, 'cover get_normal_radius pole', abs(rnPol - refW.SemimajorAxis^2 / refW.SemiminorAxis) < 1e-6);

    %% ===== remaining aerospace entry points =====
    % claunch2ecef with radian angles: independent rotation + core ECEF origin.
    launch = [120; -340; 55];
    AT = deg2rad(30); BT = deg2rad(20); LT = deg2rad(40);
    Rref = roty(pi / 2 + AT) * rotx(-BT) * rotz(pi / 2 - LT);
    [ex0, ey0, ez0] = geodetic2ecef([aW, sqrt((1 - bW^2/aW^2))], lat0, lon0, alt0, 'degrees');
    pRef = Rref * launch + [ex0; ey0; ez0];
    % In radians mode the reference geodetic coordinates are radians too.
    pGot = claunch2ecef(launch, AT, BT, LT, deg2rad(lat0), deg2rad(lon0), alt0, 'angleUnit', 'radians');
    results = add(results, 'cover claunch2ecef vs independent R + core ECEF', near(pGot, pRef, tolPos));

    % Same physical point in degrees mode. This is the DEFAULT unit and must
    % agree with the radian truth: the frame-geometry quarter turn is a
    % constant (90 deg), not pi/2 degrees. Earlier code mixed the radian
    % literal into the degree sum and was off by ~280 m.
    pDeg = claunch2ecef(launch, 30, 20, 40, lat0, lon0, alt0, 'angleUnit', 'degrees');
    results = add(results, 'cover claunch2ecef degrees mode = radian truth', near(pDeg, pRef, tolPos));

    % caer2eci: cross-check against the independent cgeodetic2ecef->cecef2eci
    % path; runs only when the Aerospace Toolbox is available.
    if exist('siderealTime', 'file') || exist('siderealTime', 'builtin')
        utc = datetime(2024, 1, 1, 12, 0, 0, 'TimeZone', 'UTC');
        [azR, elR, rsR] = cenu2aer(1000, 2000, 300);
        [xeRef, yeRef, zeRef] = aer2ecef(azR, elR, rsR, lat0, lon0, alt0, sph, 'degrees');
        [xiRef, yiRef, ziRef] = cecef2eci(utc, xeRef, yeRef, zeRef);
        eci = caer2eci(utc, azR, elR, rsR, lat0, lon0, alt0);
        results = add(results, 'cover caer2eci vs core aer2ecef + ECI rotation', ...
            near(eci, [xiRef; yiRef; ziRef], tolPos));
    else
        fprintf('  SKIP caer2eci check (Aerospace Toolbox not present)\n');
    end

end

function ok = near(actual, expected, tol)
    ok = all(isfinite(actual(:))) && all(isfinite(expected(:))) && ...
         numel(actual) == numel(expected) && max(abs(actual(:) - expected(:))) < tol;
end

function results = add(results, name, passed)
    results(end + 1) = struct('name', name, 'passed', logical(passed)); %#ok<AGROW>
end

% Independent rotation primitives used by the claunch2ecef benchmark.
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
