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
  `tests/test_regression.m` are skipped when it is unavailable.
- MATLAB Mapping Toolbox — not required. The accuracy comparison in
  `tests/accuracy.m` uses the core geodesy functions in `toolbox/shared/geodesy`
  and the `oblateSpheroid` class, both shipped with base MATLAB.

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

- Self-contained regression / round-trip checks (`tests/test_regression.m`): core
  geodetic assertions plus aerospace extension checks. ECI checks are conditional
  on the Aerospace Toolbox.
- External-value comparison (`tests/accuracy.m`): all 12 core conversions are
  checked against MATLAB core geodesy reference functions
  (`toolbox/shared/geodesy`) using a WGS84 `oblateSpheroid`. No Mapping Toolbox
  license is required.

Both entry points are automated in CI (`.github/workflows/ci.yml`). From a shell:

- `matlab -batch "addpath('.'); addpath('tests'); test_regression"`
- `matlab -batch "addpath('.'); addpath('tests'); accuracy"`

`tests/accuracy.m` is a function returning `[tf, results]`; it raises an error
when any comparison fails, so a regression can no longer pass silently.
`tests/test.m` and `tests/test_angle.m` apply an element-wise `abs()` relative-error
check with tolerance 1e-6. Under that tolerance all 12 comparisons pass with
relative error below 1e-6, i.e. accuracy better than 99.9999% (the earlier
"> 96%" figure was a conservative lower bound). The aerospace extension is
covered only by self-consistency checks, not by external ground truth.

## Function List

In the toolbox, the meaning of function parameters is as follows

|      Variable      |          |             Meaning              |               Unit               |
| :----------------: | :------: | :------------------------------: | :------------------------------: |
|      X, Y, Z       | required |    target's ECEF coordinates     |                                  |
| xEast, yNorth, zUp | required |    target's  ENU coordinates     |             m, m, m              |
|   lat, lon, alt    | required |  target's geodetic coordinates   |           deg, deg, m            |
|  lat0, lon0, alt0  | required | reference's geodetic coordinates |           deg, deg, m            |
|  az, elev, rslant  | required |  target's spherical coordinates  |          azdeg, deg, m           |
|   options.spheroid    | optional |   `refEllipsoid` object; default `refEllipsoid('wgs84','m')` | `'wgs84'`, `'grs80'`, `'cgcs2000'` (passed to the constructor) |
|    options.angleUnit    | optional |        input's angle unit        | `'degrees'` (default) or `'radians'` |
|   options.angleUnitOut  | optional |       output's angle unit        | `'degrees'` (default) or `'radians'` |

> All optional arguments are MATLAB name-value options (R2019b+ `arguments`
> block), **not** positional parameters. `spheroid` is a `refEllipsoid` object;
> construct it first with `refEllipsoid('wgs84', 'm')`. The `'wgs84'` / `'grs80'`
> values in the old table described the constructor's `name` argument, not a
> direct option value.

In the toolbox, the function calling syntax is as follows (all 12 signatures verified against source):

- No reference point position information required
  - ECEF to Geodetic
    - `[lat, lon, alt] = cecef2geodetic(X, Y, Z, 'angleUnitOut', 'degrees')`
  - Geodetic to ECEF
    - `[X, Y, Z] = cgeodetic2ecef(lat, lon, alt, 'angleUnit', 'degrees')`
  - ENU to AER
    - `[az, elev, rslant] = cenu2aer(xEast, yNorth, zUp, 'angleUnitOut', 'degrees')`
  - AER to ENU
    - `[xEast, yNorth, zUp] = caer2enu(az, elev, rslant, 'angleUnit', 'degrees')`
- Reference point position information required
  - ECEF to ENU
    - `[xEast, yNorth, zUp] = cecef2enu(X, Y, Z, lat0, lon0, alt0, 'spheroid', refEllipsoid('wgs84','m'), 'angleUnit', 'degrees')`
  - ENU to ECEF
    - `[X, Y, Z] = cenu2ecef(xEast, yNorth, zUp, lat0, lon0, alt0, 'spheroid', refEllipsoid('wgs84','m'), 'angleUnit', 'degrees')`
  - ENU to Geodetic
    - `[lat, lon, alt] = cenu2geodetic(xEast, yNorth, zUp, lat0, lon0, alt0, 'spheroid', refEllipsoid('wgs84','m'), 'angleUnitOut', 'degrees')`
  - Geodetic to ENU
    - `[xEast, yNorth, zUp] = cgeodetic2enu(lat, lon, alt, lat0, lon0, alt0, 'spheroid', refEllipsoid('wgs84','m'), 'angleUnit', 'degrees')`
  - AER to Geodetic
    - `[lat, lon, alt] = caer2geodetic(az, elev, rslant, lat0, lon0, alt0, 'spheroid', refEllipsoid('wgs84','m'), 'angleUnit', 'degrees')`
  - Geodetic to AER
    - `[az, elev, rslant] = cgeodetic2aer(lat, lon, alt, lat0, lon0, alt0, 'spheroid', refEllipsoid('wgs84','m'), 'angleUnitOut', 'degrees')`
  - ECEF to AER
    - `[az, elev, rslant] = cecef2aer(X, Y, Z, lat0, lon0, alt0, 'spheroid', refEllipsoid('wgs84','m'), 'angleUnitOut', 'degrees')`
  - AER to ECEF
    - `[X, Y, Z] = caer2ecef(az, elev, rslant, lat0, lon0, alt0, 'spheroid', refEllipsoid('wgs84','m'), 'angleUnit', 'degrees')`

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

`config/earth.json` holds two physical constants (`mu`, Earth's gravitational
parameter, and `omega`, Earth's rotation rate) as a placeholder carried over
from the sibling toolbox. **No function currently reads this file** — the ECI
transforms obtain these values from the Aerospace Toolbox instead. It is kept
for provenance only; do not expect editing it to affect any computation.

## Maturity

Functions fall into two tiers. This distinction matters when deciding whether a
result can be trusted as a measurement rather than as a self-consistent demo.

| Tier | Functions | Validation |
| :-- | :-- | :-- |
| **Verified** — reference ellipsoid model, coordinate conversions, quaternion/attitude, rotations, units, covariance/error propagation | `refEllipsoid`, all `c*` core conversions, `q*`, `quat_*`, `rotate_*`, `u*`, `cov_*`, `err_*`, `get_*` | Formulas checked against MATLAB core geodesy in `tests/accuracy.m` (asserting, CI-enforced); round-trip assertions in `tests/test_regression.m`; no external ground truth for covariance/error helpers (Jacobian form only) |
| **Reconstructed** — semantics inferred from the schema; round-trip self-consistency only | `claunch2body`, `claunch2vel`, `cvel2launch`, `unedv2euler`, `rlaunch2vel`, `cant2rfc`, `crfc2ant`, `cant2platform`, `cplatform2ant` | Self-consistency checks in `tests/test_regression.m` only; no independent ground-truth constants. Each source file carries a `STATUS: RECONSTRUCTED` marker on line 2. |

A third group — `cecef2flight`, `cflight2ecef`, `cecef2eci`, `ceci2ecef`,
`caer2eci`, `ceci2aer`, `cgps2aer`, `look_at_spheroid`, `cen2ar`,
`err_enu2aer`, `err_ecef2aer` — was repaired from previously broken stubs and
now passes round-trip checks, but likewise has no external ground-truth
assertion. Treat them as verified-in-form, not calibrated-in-value.

Do not use a Reconstructed function to produce authoritative numerical output
without supplying an independent definition of its intended frame semantics.
See Known limitations below for the specific assumptions made.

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
`tests/test_regression.m` (self-consistency only — no external ground-truth
constants are asserted).
