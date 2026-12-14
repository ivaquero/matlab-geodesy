% Calculation: intersection of sight line and ellipsoid
%
% Syntax:
%   [lat, lon, rslant] = look_at_spheroid(lat0, lon0, alt0, az, tilt, options)
%
% Input:
%   [lat0, lon0, alt0]      geodetic coordinates of the observation point in [deg, deg, m]
%   [az, tilt]              azimuth and inclination of the observation point in [deg, deg]
%   options.spheroid        Reference ellipsoid model: 'wgs84' (default) or 'grs80'
%   options.angleUnit       Input's angle unit in 'degrees' (default) or 'radians'
%   options.angleUnitOut    Output's angle unit in 'degrees' (default) or 'radians'
% Output:
%   [lat, lon, rslant]      Coordinates of intersection of sight line and ellipsoid in [deg, deg, m]
% Attention:
%

function [lat, lon, rslant] = look_at_spheroid(lat0, lon0, alt0, az, tilt, options)

    arguments
        lat0 {mustBeReal}
        lon0 {mustBeReal}
        alt0 {mustBeReal, mustBeNonnegative}
        az {mustBeReal}
        tilt {mustBeReal}
        options.spheroid (1, 1) refEllipsoid = refEllipsoid('wgs84', 'm')
        options.angleUnit (1, 1) string = 'degrees'
        options.angleUnitOut (1, 1) string = 'degrees'
    end

    switch options.angleUnit
        case 'degrees'
            elev = tilt - 90;
        case 'radians'
            elev = tilt - pi / 2;
        otherwise , error('Incorrect Input Angle Unit!');
    end

    % ellipsoid semi-axes (equatorial axes are equal)
    A = options.spheroid.SemimajorAxis;
    C = options.spheroid.SemiminorAxis;

    % unit sight-line direction: ENU -> ECEF
    [eEast, nNorth, uUp] = caer2enu(az, elev, 1., 'angleUnit', options.angleUnit);
    [dX, dY, dZ] = cenu2ecefv(eEast, nNorth, uUp, lat0, lon0, 'angleUnit', options.angleUnit);

    % observer position in ECEF
    [x0, y0, z0] = cgeodetic2ecef(lat0, lon0, alt0, 'spheroid', options.spheroid, 'angleUnit', options.angleUnit);

    % intersect line P(t) = O + t * D with X^2/A^2 + Y^2/A^2 + Z^2/C^2 = 1
    ia = 1 / A ^ 2;
    ic = 1 / C ^ 2;
    qa = ia * (dX .^ 2 + dY .^ 2) + ic * dZ .^ 2;
    qb = 2 * (ia * (x0 .* dX + y0 .* dY) + ic * z0 .* dZ);
    qc = ia * (x0 .^ 2 + y0 .^ 2) + ic * z0 .^ 2 - 1;

    disc = qb .^ 2 - 4 * qa .* qc;
    rslant = (-qb - sqrt(max(disc, 0))) ./ (2 * qa);

    % when there is no real intersection or the hit is behind the observer, return NaN
    rslant(disc < 0 | rslant < 0) = NaN; % dividing line

    x = x0 + rslant .* dX;
    y = y0 + rslant .* dY;
    z = z0 + rslant .* dZ;

    % altitude should be 0
    [lat, lon, ~] = cecef2geodetic(x, y, z, 'spheroid', options.spheroid, 'angleUnitOut', options.angleUnitOut);

end
