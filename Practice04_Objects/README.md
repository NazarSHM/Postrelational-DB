# Practice 04 — Objects in InterSystems IRIS

Implementation of the [IoT class diagram from Practice 03](../Practice03_ClassDiagram/).
The model uses six domain classes and a separate demonstration class.

## Object model

| Class | Objects per run | Persistence |
|---|---:|---|
| IoT.DeviceHub | 2 | Persistent |
| IoT.Device | 0 direct instances | Abstract persistent superclass |
| IoT.Sensor | 2 | Persistent (extends Device) |
| IoT.Actuator | 2 | Persistent (extends Device) |
| IoT.Location | 4 | Embedded serial objects, saved with their devices |
| IoT.Reading | 4 | Persistent children (two per sensor) |

The hub's unique Code identifies it. Each device has a location and two tags.
Sensors have two keyed thresholds and two timestamped readings. Actuators
reference the sensor of their hub and contain a character-stream manual.
Both actuator power values satisfy the 1–5000 W constraint.
Calibration offsets, thresholds and readings use decimal scale 2, so fractional values are retained.

## Running on IRIS

The source directory contains seven UDL class files. Copy it into the
existing Docker container (PowerShell, from this practice directory):

```powershell
docker start postrelational-iris
docker exec postrelational-iris mkdir -p /tmp/practice04
docker cp .\src\. postrelational-iris:/tmp/practice04/
docker exec -it postrelational-iris iris session iris -U USER
```

At the `USER>` prompt, load and compile all class definitions together
(they have circular relationship dependencies):

```objectscript
Set sc=$SYSTEM.OBJ.LoadDir("/tmp/practice04","ck")
If $SYSTEM.Status.IsError(sc) Do $SYSTEM.Status.DisplayError(sc)
```

Run only after successful compilation:

```objectscript
Set sc=##class(IoT.Practice04).Run()
```

The method prints the database IDs of the two new hubs and a command for
reopening them. Exit the session using `HALT`, then open a fresh session:

```powershell
docker exec -it postrelational-iris iris session iris -U USER
```

Run the printed Show command, replacing the example IDs with the actual IDs:

```objectscript
Do ##class(IoT.Practice04).Show(1,2)
```

Check that each hub has two devices, each sensor has two readings, and
all other properties appear in the terminal. The value in the Power field
should be 60 W or 120 W. Both relationship collections are traversed with
GetNext rather than assuming integer positions.

Run() saves a complete batch inside a transaction, checks each %Status
and rolls back that batch on error. A durable sequence in
^Practice04DemoSequence supplies unique demo codes; running again creates
a new batch without deleting the previous records. The sequence may have
gaps after an unsuccessful run.

## Complexity

For D devices, T tags, A threshold elements and R readings, creation and
readback traverse the objects and collections in O(D + T + A + R)
application-level operations (excluding database index lookups and I/O).
For this fixed demonstration dataset the number of records is constant.

## Verified result

Compiled successfully in InterSystems IRIS Community 2026.1 (Docker Desktop, WSL 2). The initial batch exposed integer rounding for %Decimal. After setting SCALE=2, all seven classes were recompiled and the second batch was saved and read back successfully.

- Hub IDs: 3 and 4, two devices per hub.
- Temperature readings: 23.5 and 24.2 C; calibration offset: 0.2.
- Humidity readings: 58.2 and 54.7 %RH; calibration offset: -0.5.
- Four embedded locations, four readings, sensor references and character streams were read back.

The first test batch was retained; the corrected results above refer to the second batch.
