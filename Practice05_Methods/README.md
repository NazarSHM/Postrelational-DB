# Practice 05 — Methods and unit testing

Extends the working IoT model from [Practice 04](../Practice04_Objects/).
Import Practice 04 first, including its decimal-scale correction. The two
source files here update the actuator and add the generation helper.

## Always-computed property

`IoT.Actuator.CurrentPower` is a calculated, transient property with a
custom getter, `CurrentPowerGet()`. It returns the rated power if the
actuator is active and zero otherwise. This is an estimate based on
the configured rating, not a sensor measurement.

## Automatic data generation

`IoT.Practice05.Generate(3)` creates a batch of three hubs, three sensors,
three actuators, six embedded locations, and six readings. Each generated
item has sensible property values and relationships. Sensor readings,
offsets and power ratings vary across batches. The parameter accepts
between 1 and 50 hubs. The abstract Device is instantiated through its
two concrete subclasses; embedded locations are saved with devices.

New batches use distinct codes (`P05-<batch>-<number>`) and do not erase
data from earlier practices. A failed batch is rolled back.

## Tests

`IoT.Tests.Objects` extends the native `%UnitTest.TestCase` class.

| Test method | What it verifies |
|---|---|
| TestCreation | Save and reopen a hub |
| TestComputedPower | Getter updates when state or power rating changes |
| TestUniqueCode | Reject a duplicate hub code |
| TestRequiredFields | Reject missing Code or Name |
| TestPowerLimits | Reject 0 and 5001 W; accept 1 and 5000 W |
| TestOneManyDeletion | Block deletion of a hub containing a device; allow deletion after the device is removed |
| TestParentChildrenDeletion | Deleting a sensor removes both child readings |
| TestDeletion | Save and delete an independent hub |

All database-changing test methods use newly created objects inside their
own transactions and roll back before logging assertions. They do not
delete or modify previously saved IoT data. Temporary test ID sequences
can have gaps.

## Compile and run on the existing IRIS container

In the practice folder on Windows, execute:

```powershell
docker start postrelational-iris
docker exec postrelational-iris mkdir -p /tmp/practice05/src /tmp/practice05/tests
docker cp .\src\. postrelational-iris:/tmp/practice05/src/
docker cp .\tests\. postrelational-iris:/tmp/practice05/tests/
docker exec -it postrelational-iris iris session iris -U USER
```

At the USER prompt:

```objectscript
Set sc=$SYSTEM.OBJ.LoadDir("/tmp/practice05/src","ck")
If $SYSTEM.Status.IsError(sc) Do $SYSTEM.Status.DisplayError(sc)
```

After successful compilation, generate demonstration data:

```objectscript
Set sc=##class(IoT.Practice05).Generate(3)
```

Execute the official unit-test framework over the dedicated tests directory:

```objectscript
Set ^UnitTestRoot="/tmp/practice05"
Do ##class(%UnitTest.Manager).RunTest("tests","/nodelete")
```

Check the output for eight passed test methods. A failure is an actual
test failure, not a reason to modify the assertion to make it pass.
## Verified result

Compiled successfully in IRIS Community 2026.1 (Docker Desktop, WSL 2). Generate(3) saved three hubs (IDs 5, 6, 7), three sensors, three actuators, six embedded locations and six readings. The computed power values were 59, 0 and 129 W.

The initial power-limit test exposed a missing required embedded Location.Building field in the test fixture. It was populated without changing the assertions. The final native unit-test run passed all 8 test methods and all 32 assertions: `All PASSED`.


## Complexity

For N hubs, generation creates N sensors, N actuators, and 2N readings.
The application-level time and output size are O(N); database operations
and their index costs are additional. The getter has O(1) time and space.
