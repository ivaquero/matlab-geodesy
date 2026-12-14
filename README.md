# Coordinate Transformation Toolbox

Geodetic coordinate transformations with an integrated aerospace extension
(quaternion/attitude, flight/ECI frames, launch/body orientation and
antenna/platform/RFC projections). The extension previously lived in the sibling
`matlab-geodesyx` toolbox and is now part of this repository.

## Software requirements

- MATLAB > R2019a
- MATLAB Aerospace Toolbox — optional; required only by the Earth-centered
  inertial transforms (`cecef2eci`, `ceci2ecef`, `caer2eci`, `ceci2aer`), which
  call `siderealTime` and `juliandate`. The corresponding checks in
  `test/test_regression.m` are skipped when it is unavailable.
- MATLAB Mapping Toolbox — optional; required only by the accuracy comparison
  in `test/accuracy.m`.

> Some machines may not be able to display UTF-8 characters due to backward configuration. Please use an advanced editor to open and view the original file.

## Design Principle

This toolbox is designed based on the MATLAB's `Mapping` toolbox, and reduces the learning cost for users and the testing cost for developers by ensuring high similarity and readability with the official API.

Its main design principles are as follows

- Function name adopt name pattern in the `Mapping` toolbox, while
  - add prefix `c` to the coordiate transformation function
  - add prefix `q` to the quaternion function
  - add prefix `u` to the unit conversion function
  - add prefix `cov_` to the covariance function
  - add prefix `err_` to the error function
  - add prefix `get_` to the calculation function
- Input includes parameter type verification
- Output dimension flexibility
- Only use MATLAB builtin functions (except the Aerospace Toolbox calls noted above)
- Reference ellipsoid model is written in object-oriented form to facilitate subsequent expansion
- Encoding only uses UTF-8

## Schemas

![geodesy schema](docs/geodesy.drawio.png)

![aerospace extension schema](docs/geodesyx.drawio.png)

> Dotted line in the schematic diagram indicates indirect transformation, which may cause cumulative errors

## Test Method

Function testing uses a combination of the following two methods

- Self-contained regression / round-trip checks (`test/test_regression.m`): no
  Mapping Toolbox dependency; core geodetic assertions plus aerospace extension
  checks. ECI checks are conditional on the Aerospace Toolbox.
- Comparison with MATLAB Mapping toolbox results (comparison precision):
  `test/test.m` and `test/accuracy.m`.

Specific operations are to open `test/test_regression.m` or `test/test.m` with
MATLAB, click `Editor` -> click `Run`. From a shell, the regression suite can be
run with `matlab -batch "addpath('.'); test/test_regression"`.

After testing, the accuracy of the transformation functions in the current toolbox is > 96%

## Function List

In the toolbox, the meaning of function parameters is as follows

|      Variable      |          |             Meaning              |               Unit               |
| :----------------: | :------: | :------------------------------: | :------------------------------: |
|      X, Y, Z       | required |    target's ECEF coordinates     |                                  |
| xEast, yNorth, zUp | required |    target's  ENU coordinates     |             m, m, m              |
|   lat, lon, alt    | required |  target's geodetic coordinates   |           deg, deg, m            |
|  lat0, lon0, alt0  | required | reference's geodetic coordinates |           deg, deg, m            |
|  az, elev, rslant  | required |  target's spherical coordinates  |          azdeg, deg, m           |
|      spheroid      | optional |    reference ellipsoid model     | 'wgs84' (default), 'grs80' or 'cgcs2000' |
|     angleUnit      | optional |        input's angle unit        | 'degrees' (default) or 'radians' |
|    angleUnitOut    | optional |       output's angle unit        | 'degrees' (default) or 'radians' |

In the toolbox, the function calling syntax is as follows

- No reference point position information required
  - ECEF to Geodetic
    - `[lat, lon, alt] = cecef2geodetic(X, Y, Z, angleUnitOut)`
  - Geodetic to ECEF
    - `[X, Y, Z] = cgeodetic2ecef(lat, lon, alt, angleUnit)`
  - ENU to AER
    - `[az, elev, rslant] = cenu2aer(xEast, yNorth, zUp, angleUnitOut)`
  - AER to ENU
    - `[xEast, yNorth, zUp] = caer2enu(az, elev, rslant, angleUnit)`
- Reference point position information required
  - ECEF to ENU
    - `[xEast, yNorth, zUp] = cecef2enu(X, Y, Z, lat0, lon0, alt0, spheroid, angleUnit)`
  - ENU to ECEF
    - `[X, Y, Z] = cenu2ecef(xEast, yNorth, zUp, lat0, lon0, alt0, spheroid, angleUnit)`
  - ENU to Geodetic
    - `[lat, lon, alt] = cenu2geodetic(xEast, yNorth, zUp, lat0, lon0, alt0, spheroid, angleUnitOut)`
  - Geodetic to ENU
    - `[xEast, yNorth, zUp] = cgeodetic2enu(lat, lon, alt, lat0, lon0, alt0, spheroid, angleUnit)`
  - AER to Geodetic
    - `[lat, lon, alt] = caer2geodetic(az, elev, rslant, lat0, lon0, alt0, spheroid, angleUnit)`
  - Geodetic to AER
    - `[az, elev, rslant] = cgeodetic2aer(lat, lon, alt, lat0, lon0, alt0, spheroid, angleUnitOut)`
  - ECEF to AER
    - `[az, elev, rslant] = cecef2aer(X, Y, Z, lat0, lon0, alt0, spheroid, angleUnitOut)`
  - AER to ECEF
    - `[X, Y, Z] = caer2ecef(az, elev, rslant, lat0, lon0, alt0, spheroid, angleUnit)`

### Aerospace extension functions

All functions below live in the toolbox root and are available once the
repository root is on the MATLAB path. Signatures and argument conventions are
documented in each function's header comment.

- Quaternion and attitude: `qangle2quat`, `qangle2rot`, `qeuler2rot`,
  `qquat2euler`, `qquat2rot`, `qrot2euler`, `qrot2quat`, `quat_conj`, `quat_prod`
- Axis rotations: `rotate_x`, `rotate_y`, `rotate_z`
- Flight and ECI frames: `cecef2flight`, `cflight2ecef`, `cecef2eci`,
  `ceci2ecef`, `caer2eci`, `ceci2aer`, `cgps2aer`
- Launch / velocity / body orientation: `cbody2launch`, `claunch2body`,
  `claunch2ecef`, `claunch2vel`, `cvel2launch`, `unedv2euler`, `rlaunch2vel`
- Antenna / platform / RFC projections: `cenu2rfc`, `renu2rfc`, `crfc2enu`,
  `crfc2uvr`, `cant2rfc`, `crfc2ant`, `cant2platform`, `cplatform2ant`
- Units and geometry helpers: `uangle2dms`, `udms2angle`, `get_elev_by_hr`,
  `get_h_by_er`, `get_rslant_by_enh`

## Dependencies

The aerospace functions use the core geodetic layer (`refEllipsoid`,
`cgeodetic2ecef`, `cecef2geodetic`, `cecef2enu`, `cecef2enuv`, `cenu2ecefv`,
`cenu2aer`, `caer2ecef`, `cen2ar`). Both layers are now shipped in this
repository, so no sibling toolbox needs to be added to the path. The ECI
functions additionally depend on the MATLAB Aerospace Toolbox.

## Known limitations

The launch/velocity/body orientation stubs and the antenna/platform/RFC spherical
projection family were previously non-functional (they called undefined helpers
`unedv2euler` / `rlaunch2vel` and used a garbled `M` projection). They have been
reconstructed, but because the schema and the toolbox never defined the exact
original semantics, the reconstruction follows the toolbox's own conventions and
makes a few explicit assumptions. Review these before relying on the results:

- Launch / velocity orientation — `claunch2body`, `claunch2vel`, `cvel2launch`
  (with the new helpers `unedv2euler`, `rlaunch2vel`) now form exact inverses of
  the runnable `cbody2launch`. The body/velocity attitude is inferred from the
  velocity vector as heading + flight-path angle with **zero bank** (roll is not
  observable from a single velocity vector); `lift` / `side_force` and any
  angle-of-attack / sideslip generalization are accepted but **not** used. Supply
  explicit Euler angles via `cbody2launch` when the full attitude is known.
- Antenna / platform / RFC projection — `cant2rfc` / `crfc2ant` rotate the target
  into the boresight frame via `renu2rfc` and extract spherical coordinates with
  the `matlab-geodesy` `cenu2aer` convention. `cant2platform` / `cplatform2ant`
  treat the platform frame as the ENU reference frame, because no separate
  platform-frame rotation exists in the schema; the reference `az0` / `elev0` /
  `rslant0` therefore do not affect the platform result.
- `claunch2ecef` was already runnable and is confirmed correct; note the schema's
  Ground→ECEF edge mislabels the middle term as `R_z(B_T)` — the inverse edge and
  the code both use `R_x(B_T)`.

All of the above are exercised by round-trip self-checks in
`test/test_regression.m` (self-consistency only — no external ground-truth
constants are asserted).
