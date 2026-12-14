% Coordinate Transformation: Geodetic ==> ECEF
%
% Syntax:
%   varargout = cgeodetic2ecef(lat, lon, alt, options)
%
% Input:
%   [lat, lon, alt]         Target's geodetic coordinates in [deg, deg, m]
%   options.spheroid        Reference ellipsoid model: 'wgs84' (default) or 'grs80'
%   options.angleUnit       Input's angle unit in 'degrees' (default) or 'radians'
% Output:
%   varargout               Target's ECEF coordinates in [m, m, m]
% Attention:
%

function varargout = cgeodetic2ecef(lat, lon, alt, options)

    arguments
        lat {mustBeReal}
        lon {mustBeReal}
        alt {mustBeReal}
        options.spheroid (1, 1) refEllipsoid = refEllipsoid('wgs84', 'm')
        options.angleUnit (1, 1) string = 'degrees'
    end

        lat = internal.angleUnitApply(options.angleUnit, lat, 'in');
        lon = internal.angleUnitApply(options.angleUnit, lon, 'in');

    % reference ellipsoid properties
    N = get_normal_radius(lat, 'spheroid', options.spheroid);
    e2 = options.spheroid.Eccentricity2;

    % transformation to ECEF
    x = (N + alt) .* cos(lat) .* cos(lon);
    y = (N + alt) .* cos(lat) .* sin(lon);
    z = (N * (1 - e2) + alt) .* sin(lat);

    [varargout{1:nargout}] = internal.packOutputs(nargout, [x, y, z], x, y, z);

end
