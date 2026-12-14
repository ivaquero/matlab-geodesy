% State error covariance transformation matrix: ENU ==> ECEF
% Syntax:
%   M_enu2ecef = covm_enu2ecef(lat, lon, options)
%
% Input:
%   [lat, lon]              Target's geodetic coordinates in [deg, deg]
%   options.spheroid        Reference ellipsoid model: 'wgs84' (default) or 'grs80'
%   options.angleUnit       Input's angle unit in 'degrees' (default) or 'radians'
% Output:
%   M_enu2ecef              Rotation matrix transforming ENU to ECEF
% Attention:
%

function M_enu2ecef = covm_enu2ecef(lat, lon, options)

    arguments
        lat {mustBeReal}
        lon {mustBeReal}
        options.spheroid (1, 1) refEllipsoid = refEllipsoid('wgs84', 'm')
        options.angleUnit (1, 1) string = 'degrees'
    end

        lat = internal.angleUnitApply(options.angleUnit, lat, 'in');
        lon = internal.angleUnitApply(options.angleUnit, lon, 'in');

    M_enu2ecef = [ ...
                      -sin(lon), -sin(lat) * cos(lon), cos(lat) * cos(lon); ...
                      cos(lon), -sin(lat) * sin(lon), cos(lat) * sin(lon); ...
                      0, cos(lat), sin(lat)];
end
