# Step 0: Design the robot

**Goal:** a design you can build. That means a chosen drive configuration, real dimensions, where every part goes, a weight estimate, and a CAD model that exports straight into the simulator (Step 2).
**Time:** a few evenings. **Cost:** $0.
**Status:** Planned. The parts were ordered on 2027-01-01 (D-028). Waiting for them to arrive, then the measurements in section 1.

The drive configuration is **not formally confirmed** (`../DECISIONS.md`, D-002), but the ordered parts are for two wheels plus a caster, with a 3D-printed shell and the RPLIDAR S3 on top (D-027, D-028). This guide covers both main options, a 2-wheel differential drive with a caster and a 4-wheel layout, until the choice is made. Sources for everything below are in [RESEARCH.md](../RESEARCH.md) under "Robot design references."

---

## 1. Measure what you have

The design can't be finished without these numbers. Use a ruler or calipers, and a kitchen scale. Write "unknown" rather than guessing.

**Motors** (measure one of the new 130 RPM encoder motors, not the old ones)
| What | Value |
|---|---|
| Body diameter | |
| Total length, front face to back (including gearbox and encoder, if any) | |
| Output shaft length | |
| Screw holes on the gearbox face (count, spacing, size) | |
| Order of the six wires (motor +/−, encoder power, ground, A, B) | |
| Weight | |

**New wheels** (from the motor kits; the seller says 65 mm)
| What | Value |
|---|---|
| Diameter, with the robot's weight on it | |
| Width | |

**Caster** (seller's numbers: 24 mm tall, 44 mm base, four 4 mm holes 36 mm apart)
| What | Value |
|---|---|
| Height | |

**Wheels you own: mecanum** (only if they're used)
| What | Value |
|---|---|
| Diameter | |
| Width | |
| How it attaches: fits the 6 mm D-shaft directly, or needs a coupler/hub? | |
| Rollers on ball bearings or plain bushings? (bearings strafe better) | |
| Weight | |

**The garage** (test area)
| What | Value |
|---|---|
| Floor type (hard or carpet). The biggest input to the drive decision | Hard (garage floor, user, 2027-01-01) |
| Narrowest gap the robot must fit through | |
| Tallest bump to cross (door threshold, rug edge) | |
| Low things that stick out near the floor (office chair base, bed frame rails, cables, shoes) | |
| Mirrors, glass, glossy or matte-black furniture near floor level | |
| Should it drive under the bed or desk? Clearance underneath | |

**Printer**
| What | Value |
|---|---|
| Printer and bed size | Bambu Lab P1S, about 256 × 256 mm (not measured) |
| Filament on hand (PLA, PETG, …) | |

---

## 2. Decide the drive configuration (D-002)

| Option | Good for | Watch out for |
|---|---|---|
| **2-wheel differential + caster** | Simplest, most tutorials, fine on carpet, uses 2 owned motors | Needs 2 regular wheels and a caster (~$15, or print the wheels) |
| **4-wheel mecanum** | Moves sideways; owned wheels; large odometry error makes the EKF gain obvious | Poor on carpet; all 4 wheels must stay on the floor; more motors, wiring and tuning |
| 4-wheel skid steer | Uses all 4 motors | Wheels scrub sideways when turning, so turning odometry is poor |

Decide with the floor type and the measurements in hand. Record the user's choice in `DECISIONS.md` (D-002, status "accepted"). Then delete the parts of this guide that no longer apply.

---

## 3. Requirements

**For every layout**

| # | Requirement | Why |
|---|---|---|
| R1 | Fits through the narrowest gap with at least 10 cm to spare | Nav2 keeps a safety margin around the robot. Too tight and it refuses to plan through |
| R2 | Compact. It spins in place within a small circle | When it turns in place, its corners sweep a circle. Round or near-square shapes need the least room |
| R3 | Lidar is the **highest point**, centered, with a clear 360° view | Anything above the lidar (cables, a Pi, standoffs) blocks part of the scan |
| R4 | Lidar as **low** as possible (aim for a scan plane around 15–20 cm) | A 2D lidar sees one horizontal slice. Everything below it is invisible, so lower is safer |
| R5 | Clears your tallest threshold or rug edge | Small wheels and casters get stuck on edges |
| R6 | Battery comes out without taking the robot apart. Switch, fuse and USB ports are reachable | You'll take the battery out to charge it. You'll reflash the Pico hundreds of times |
| R7 | Robot center marked underneath, with a straight front edge | Step 13 measures end-point error against tape marks, so you need an exact point to measure from |
| R8 | Every printed part fits the printer bed | The P1S bed is about 256 × 256 mm |

**2WD + caster only**

| # | Requirement | Why |
|---|---|---|
| R9 | The drive axle passes through the center of a round (or near-round) body | It then spins in place inside its own outline, like a TurtleBot or Roomba |
| R10 | Weight mostly over the drive wheels, but enough on the caster that it can't tip | Traction comes from the drive wheels; tipping comes from too little weight on the caster side |
| R11 | One caster gives a stable three-point stance. With two casters (front and back), one must float or flex | Otherwise a drive wheel can lift off the floor |

**4-wheel layouts only**

| # | Requirement | Why |
|---|---|---|
| R12 | All 4 wheels stay on the floor with equal weight on each. Keep the heavy battery low and centered | A rigid 4-wheel frame rocks on 3 wheels on any unevenness. Mecanum can't strafe straight with a wheel lifted |
| R13 | *(mecanum)* Rollers form an **X** seen from above | The standard layout. It turns faster, and the strafing math assumes it |

---

## 4. Starting layouts

Two decks in both cases, like the TurtleBot3 and most linorobot2 builds.

**Side view (both)**
```
              [ LIDAR ]               <- highest point, scan plane ~15-20 cm
   ================================   <- top deck: Pico, buck converter, IMU (at the center), Raspberry Pi 4
   ||         standoffs          ||
   ================================   <- bottom deck: battery (low), motor driver(s), switch + fuse
```

**2WD + caster, top view of the bottom deck** (round body, axle through the center)
```
                  FRONT
               (caster)
          .-----------------.
        /    L298N  battery   \
  [W]=[motor]      +      [motor]=[W]   <- drive axle through the center (+)
        \     switch . fuse   /
          '-----------------'
                  BACK   (optional 2nd caster, must float)
```

**4-wheel, top view of the bottom deck**
```
                 FRONT
  [W]=[ motor ]        [ motor ]=[W]
          +----------------------+
          |  L298N        L298N  |
          |       BATTERY        |   <- centered, so each wheel carries the same weight
          |   switch  .  fuse    |
          +----------------------+
  [W]=[ motor ]        [ motor ]=[W]
                 BACK
```

**Rough size.** Motors sit end to end across the width, so width ≈ 2 × (wheel width + motor length) + a gap. With typical 37 mm gearmotors (~70 mm long, an estimate until measured), expect roughly 250–280 mm wide. That's similar to a TurtleBot3 Waffle (281 × 306 mm). Replace these with real numbers after section 1. **This matters for the printed shell:** the P1S bed is about 256 mm. The ordered motors look smaller than the 37 mm type, so a one-piece base may fit. Otherwise split the shell or offset the motors.

---

## 5. Design decisions (proposed, D-016)

### Chassis construction
| Option | Pros | Cons |
|---|---|---|
| A. Flat plates + printed brackets (fallback; recommended before 2026-12-30) | Stiff, flat, cheap (plywood or acrylic, ~$10). Plates can be bigger than the print bed | Need a saw and drill |
| **B. 3D-printed shell** (current idea, user 2026-12-30, not final) | No saw or drill. Electronics sit inside, and it looks finished | If it's wider than the printer bed (about 256 mm), it must be split, and seams flex |
| C. Aluminum extrusion frame | Very stiff, adjustable | Costs more, heavier |

**If the shell is printed,** it needs:
- a lid that unscrews, with the S3 on top and nothing above it
- a battery door
- openings for the USB cables and the power switch
- vents near the L298N, which gets hot
- a flat, firm spot for the IMU near the center

Measure the new motors first, then print one motor mount as a fit test before the full base.

### Keeping every wheel on the floor (4-wheel layouts only)
| Option | How it works | Verdict |
|---|---|---|
| Rigid | Everything bolted solid | Fine on a perfectly flat floor, but a wheel lifts on any unevenness |
| **Pivoting rear axle** (recommended) | Rear motors on a sub-frame that rocks on a center bolt with 2 skate bearings | About $2. The rear pair acts like one point, so all 4 wheels stay down. Add a lock pin to compare locked vs. unlocked |
| Independent springs per wheel | Each wheel sprung separately | Best contact, most complex. Overkill indoors |

A 2WD + caster robot already has a three-point stance (with one caster), so it needs none of this.

### Material
- **PETG for motor mounts and anything holding weight.** PLA softens around 60 °C and slowly bends under load near warm motors.
- PLA is fine for covers, trays and the lidar riser.

### CAD tool
| Tool | Runs on Linux? | Notes |
|---|---|---|
| **Onshape** (recommended) | Yes, in the browser | Free plan (designs are public, which suits a portfolio). The **onshape-to-robot** tool exports the assembly straight to URDF for the simulator |
| Fusion 360 | No | A problem after the planned move to Linux |
| FreeCAD | Yes | Free, but harder to learn |

### Wiring for repairs
- Plugs on every motor and encoder, so parts swap without soldering.
- Route encoder and IMU wires away from motor power wires, which are electrically noisy.
- Mount the IMU on a small foam pad at the robot's center to soak up vibration.

### Where the robot's "center" is
Put the robot's reference point (`base_link`) where it turns:
- **2WD:** the midpoint between the two drive wheels.
- **4-wheel:** the center between the 4 contact points.

Put the IMU there and the lidar directly above it. The math is simpler, and the measurement mark (R7) is the same point.

---

## 6. Weight estimate

Weigh what you have and fill in the last column. Estimates are typical values for these parts, not measurements.

| Part | Qty | Estimate each | Measured each |
|---|---|---|---|
| Gearmotor (37 mm class) | 2 (2WD) or 4 | ~170 g | |
| Wheels | 2 or 4 | depends on size | |
| Caster (2WD) | 1–2 | ~20–50 g | |
| TalentCell 12 V 6000 mAh battery | 1 | unknown, weigh it | |
| RPLIDAR S3 | 1 | unknown, weigh it | |
| Pico, L298N board(s), buck converter, IMU, wiring | — | ~100–150 g total | |
| Plates, standoffs, printed parts | — | 500–800 g total | |
| Raspberry Pi 4 | 1 | ~50 g | |
| **Total** | | **~1.5–3 kg** | |

Once the motor specs and layout are known, check that the motors can move this weight with headroom.

---

## 7. What the lidar can't see

Design and test around these. Team 15 hit some of them too.
- **Anything below the scan plane.** Shoes, cables, bags, the legs of an office chair base. The robot can hit anything between the floor and its top that doesn't reach into the scan plane. Keep the floor clear for test runs.
- **Mirrors and glass** look like open space. Cover the bottom of mirrors during tests.
- **Matte black or bumpy, textured objects** can disappear or look noisy (Team 15's toolboxes).
- **Overhangs are fine** if the lidar is the highest point. If the robot fits under, it fits; if it doesn't, the lidar sees the edge.

---

## 8. CAD to simulation

1. Sketch on paper with the measured numbers.
2. Model in Onshape: plates, motors and wheels (simple cylinders are fine), caster or extra wheels, battery, lidar, standoffs.
3. Make an assembly. Add a mate connector named `dof_...` at each driven wheel axle so onshape-to-robot turns them into joints.
4. Export the URDF with onshape-to-robot. Use simple shapes for collisions.
5. Load it in RViz, then Gazebo, in Step 2.

---

## Before printing anything
- [ ] Section 1 tables filled in
- [ ] Drive configuration decided by the user and recorded (D-002)
- [x] Encoder approach decided (D-005) and encoders ordered (built into the new motors, 2027-01-01)
- [ ] Footprint fits the narrowest gap with margin (R1)
- [ ] Turning circle fits tight spots (R2)
- [ ] Center of mass where the chosen layout needs it (Onshape shows it under mass properties)
- [ ] Nothing in the lidar's scan plane except the room
- [ ] Ground clearance beats the tallest threshold
- [ ] Every printed part fits the bed
- [ ] Motor torque check done
- [ ] URDF exported (it gets loaded in RViz in Step 2, once ROS is installed)
