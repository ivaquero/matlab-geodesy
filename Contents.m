% COORDINATE TRANSFORMATION TOOLBOX  Version 1.2
%
% Geodetic coordinate transformations with an integrated aerospace extension.
% Add all module folders with addpath(genpath(root)) before use.
% Run `tests/test_regression` for the self-contained regression suite.
% See README.md for full documentation and maturity tiers.
%
% Core coordinate transformations (toolbox root)
%   caer2ecef          Coordinate Transformation: AER ==> ECEF
%   caer2enu           Coordinate Transformation: AER ==> ENU
%   caer2geodetic      Coordinate Transformation: AER ==> Geodetic
%   caer2ned           Coordinate Transformation: AER ==> NED
%   cecef2aer          Coordinate Transformation: ECEF ==> AER
%   cecef2enu          Coordinate Transformation: ECEF ==> ENU
%   cecef2enuv         Coordinate Transformation: ECEF ==> ENU (Translation only)
%   cecef2geodetic     Coordinate Transformation: ECEF ==> Geodetic
%   cecef2ned          Coordinate Transformation: ECEF ==> NED
%   cecef2nedv         Coordinate Transformation: ECEF ==> NED (Translation only)
%   cen2ar             Coordinate Transformation: EN ==> AR
%   cenu2aer           Coordinate Transformation: ENU ==> AER
%   cenu2ecef          Coordinate Transformation: ENU ==> ECEF
%   cenu2ecefv         Coordinate Transformation: ENU ==> ECEF (Translation only)
%   cenu2geodetic      Coordinate Transformation: ENU ==> Geodetic
%   cgeodetic2aer      Coordinate Transformation: Geodetic ==> AER
%   cgeodetic2ecef     Coordinate Transformation: Geodetic ==> ECEF
%   cgeodetic2enu      Coordinate Transformation: Geodetic ==> ENU
%   cgeodetic2ned      Coordinate Transformation: Geodetic ==> NED
%   cned2aer           Coordinate Transformation: NED ==> AER
%   cned2ecef          Coordinate Transformation: NED ==> ECEF
%   cned2ecefv         Coordinate Transformation: NED ==> ECEF (Translation only)
%   cned2geodetic      Coordinate Transformation: NED ==> Geodetic
%
% Covariance and error propagation (toolbox root)
%   cov_ecef2enu       State error covariance transform: ECEF ==> ENU
%   cov_ecef2enu6      State error covariance transform: ECEF ==> ENU
%   cov_ecef2enu7      State error covariance transform: ECEF ==> ENU
%   cov_enu2ecef       State error covariance transform: ENU ==> ECEF
%   cov_enu2ecef6      State error covariance transform: ENU ==> ECEF
%   cov_enu2ecef7      State error covariance transform: ENU ==> ECEF
%   covm_enu2ecef      State error covariance transformation matrix: ENU ==> ECEF
%   err_ecef2aer       Error Propagation: ECEF ==> AER
%   err_enu2aer        Error Propagation: ENU ==> AER
%
% Units and helpers (toolbox root)
%   get_elev_by_hr     Calculation: Altitude, Slant Range, Station Height ==> Elevation
%   get_h_by_er        Calculation: Elevation, Slant Range, Station Height ==> Altitude
%   get_normal_radius  Calculation: normalized radius
%   get_rslant_by_enh  Calculation: Altitude, East, North, Station Height ==> Slant Range
%   uangle2dms         Unit Conversion: Angle => Degree-Minute-Second
%   udms2angle         Unit Conversion: Degree-Minute-Second => Angle
%
% Aerospace extension (aerospace/)
%   caer2eci           Coordinate Transformation: AER ==> ECI
%   cant2platform      Coordinate Transformation: Antenna ==> Platform
%   cant2rfc           Coordinate Transformation: Antenna ==> RFC
%   cbody2launch       Coordinate Transformation:Body ==> ENU
%   cecef2eci          Coordinate Transformation: ECEF ==> ECI
%   cecef2flight       Coordinate Transformation: ECEF ==> Flight
%   ceci2aer           Coordinate Transformation: ECI ==> AER
%   ceci2ecef          Coordinate Transformation: ECI ==> ECEF
%   cenu2rfc           Coordinate Transformation: ENU ==> RFC
%   cflight2ecef       Coordinate Transformation: Flight ==> ECEF, 6-dimensional state (position + velocity)
%   cgps2aer           Coordinate Transformation: Aircraft GPS ==>  tAER
%   claunch2body       Coordinate Transformation: Launch ==> Body
%   claunch2ecef       Coordinate Transformation: Launch ==> ECEF
%   claunch2vel        Coordinate Transformation: Launch ==> Velocity
%   cplatform2ant      Coordinate Transformation: Platform ==> Antenna
%   crfc2ant           Coordinate Transformation: RFC ==> Antenna
%   crfc2enu           Coordinate Transformation: RFC ==> ENU
%   crfc2uvr           Coordinate Transformation: RFC ==> UVR
%   cvel2launch        Coordinate Transformation: Velocity ==> Launch
%   look_at_spheroid   Calculation: intersection of sight line and ellipsoid
%   renu2rfc           Rotation Matrix: ENU ==> RFC
%   rlaunch2vel        Rotation Matrix: Launch/Ground ==> Velocity
%   unedv2euler        Euler Angles From A Velocity Vector (Launch/Ground Frame)
%
% Attitude / quaternions / rotations (attitude/)
%   qangle2quat        Quaternion: axis-angle ==> quaternion (Hamilton w,x,y,z)
%   qangle2rot         Rotation Matrix: axis-angle ==> rotation matrix (active Rodrigues form)
%   qeuler2rot         Rotation Matrix: Euler angles (phi, theta, psi) ==> rotation matrix
%   qquat2euler        Quaternion ==> Euler angles (phi, theta, psi)
%   qquat2rot          Quaternion ==> Rotation Matrix (Hamilton w,x,y,z)
%   qrot2euler         Rotation Matrix ==> Euler angles (phi, theta, psi)
%   qrot2quat          Helper function.
%   quat_conj          Helper function.
%   quat_prod          Helper function.
%   rotate_x           Rotation Matrix: Rotate Around X-Axis
%   rotate_y           Rotation Matrix: Rotate Around Y-Axis
%   rotate_z           Rotation Matrix: Rotate Around Z-Axis
%
% Classes (@refEllipsoid/)
%   refEllipsoid         Reference ellipsoid model (wgs84 / grs80 / cgcs2000)
