extends RefCounted
## Dylan J. Distances in metres, speeds in m/s, accelerations in m/s².
## Grounded reach keeps the stick upgrade valuable. A roof or a fast
## approach buys room to aim for the next block before falling past it.
const REACH := 26.
const AIR_REACH := 43.
const SNAP := .24 # fraction of screen height
const STICK := .045 # hysteresis on an existing lock
const AIR_ASSIST := .085
const MIN_HEIGHT := 3.
const TIP_SPEED := 197.
const TIP_MIN_SECONDS := .052
const TIP_MAX_SECONDS := .159

const GRAVITY := 23.
const SPEED_LIMIT := 28.
const TAKEOFF_FORWARD := 16.5
const TAKEOFF_UP := 15.7
const PUSH_TIME := .18
const PUMP := 10.5
const TURN := 16.
const AIR_CONTROL := 8.
const DRAG := .029
const AIR_DRAG := .040
const MIN_LINE := 2.75
const CATCH_BRAKE := 106. # m/s² at the end of a fast outward cast
const MAX_PAYOUT := 4. # m, available only during the initial catch
const CLEARANCE := 1.2
const SKIM_CLEARANCE := .36 # tight catch just before touchdown
const CUSHION := 45.
const LEDGE_LOOKAHEAD := .30
const BANK_DISTANCE := 7.5
const BANK_RATE := 3.95
const TUCK_TIME := .25
const TURN_UP := .77 # radians redirected from a low, sideways orbit
