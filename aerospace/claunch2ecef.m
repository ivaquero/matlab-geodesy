% Coordinate Transformation: Launch ==> ECEF
%
% Syntax:
%   varargout = claunch2ecef(launch, A_T, B_T, L_T, lat0, lon0, alt0, options)
%
% Input:
%   launch                          Target's launch coordinates in [m, m, m]
%   [A_T, B_T, L_T]                 Declination angles between coordinate systems in [deg, deg, deg]
%   [lat0, lon0, alt0]              Reference's geodetic coordinates in [deg, deg, m]
%   options.angleUnit               Angle unit of A_T/B_T/L_T and lat0/lon0: 'degrees' (default) or 'radians'
%   options.spheroid                refEllipsoid object; default refEllipsoid('wgs84','m')
% Output:
%   varargout                       Target's ECEF coordinates in [m, m, m]
% Attention:
%
% References:
%

function varargout = claunch2ecef(launch, A_T, B_T, L_T, lat0, lon0, alt0, options)

    arguments
        launch (3, 1) double
        A_T {mustBeReal}
        B_T {mustBeReal}
        L_T {mustBeReal}
        lat0 {mustBeReal}
        lon0 {mustBeReal}
        alt0 {mustBeReal}
        options.angleUnit (1, 1) string = 'degrees'
        options.spheroid (1, 1) refEllipsoid = refEllipsoid('wgs84', 'm')
    end

    % Ground -> ECEF rotation. The schema (docs/geodesyx.drawio.png) labels this
    % edge R_y(-pi/2 - A_T) R_z(B_T) R_z(L_T - pi/2); the middle R_z(B_T) is a
    % diagram typo -- the inverse edge (ECEF -> Ground) uses R_x(-B_T), so the
    % correct middle term is R_x(B_T). In the toolbox's passive rotate_* notation
    % (rotate_*(a) == R_*(-a)) that is exactly rotate_x(-B_T) below.
    %
    % The quarter-turn offset is a frame-geometry constant, not a user angle:
    % express it in the same unit as A_T/B_T/L_T BEFORE adding, so the whole
    % sum is converted exactly once. Using the literal pi/2 here would make the
    % default 'degrees' path compute deg2rad(pi/2 + A_T) instead of
    % pi/2 + deg2rad(A_T), a ~280 m positioning error.
    if options.angleUnit == "degrees"
        quarterTurn = 90;
    else
        quarterTurn = pi / 2;
    end
    rlaunch2ecef = rotate_y(quarterTurn + A_T, 'angleUnit', options.angleUnit) * rotate_x(-B_T, 'angleUnit', options.angleUnit) * rotate_z(quarterTurn - L_T, 'angleUnit', options.angleUnit);

    [ex, ey, ez] = cgeodetic2ecef(lat0, lon0, alt0, 'angleUnit', options.angleUnit, 'spheroid', options.spheroid);
    ECEF_g = [ex; ey; ez];
    ecef = rlaunch2ecef * launch + ECEF_g;

    [varargout{1:nargout}] = internal.packOutputs(nargout, ecef, ecef(1), ecef(2), ecef(3));

end
