# Practice 06 — SQL

The six IoT domain classes retain the properties and relationships from
Practices 04–05. The original data and generated objects remain valid.

## Class queries

| Class | Query | Purpose |
|---|---|---|
| IoT.DeviceHub | HubInventory() | COS query: traverse the hub data global using $ORDER, open each hub and count related devices |
| IoT.Device | OnlineDevices() | List online devices |
| IoT.Location | ByBuilding(building) | List embedded locations through their owning device's projected columns |
| IoT.Sensor | ByUnit(unit) | Filter sensors by unit |
| IoT.Actuator | ByPower(minPower) | Filter by minimum rated power |
| IoT.Reading | AllReadings() | List timestamped measurements |

The serial Location class has no independent persistent extent, so its
query reads the Location_Building and Location_Room columns of IoT.Device.

`IoT.Practice06.Run()` executes every query, a parameterized Dynamic SQL
query with an implicit `Hub->Name` join, simple Embedded SQL (COUNT),
and Embedded SQL with DECLARE/OPEN/FETCH/CLOSE. It also executes an SQL
UPDATE that fires the AFTER UPDATE trigger on IoT.Actuator and writes
the old/new state to `^Practice06PowerAudit`. The chosen Practice 05
actuator is restored to its original state inside the transaction.

## Unique versus IdKey

Changing the storage identity of a populated class in place would affect
existing object references. Therefore the IdKey experiment uses a separate
package, IoTKey, in the same USER namespace. It contains the six
Practice 04 domain classes with their package references replaced and the
same Practice 04 object-creation script. The isolated hub class changes:

```objectscript
Index CodeIdx On Code [ Unique ];  // original IoT.DeviceHub
Index CodeIdx On Code [ IdKey ];  // isolated IoTKey.DeviceHub
```

The copied script has a separate batch sequence and prints quoted string
hub IDs. The original IoT code and data remain unchanged by the experiment.

## Running

Assumes the working Practice 04–05 classes and data are already installed.
From the Practice06_SQL folder, in PowerShell:

```powershell
docker start postrelational-iris
docker exec postrelational-iris mkdir -p /tmp/practice06/src /tmp/practice06/idkey
docker cp .\src\. postrelational-iris:/tmp/practice06/src/
docker cp .\idkey\. postrelational-iris:/tmp/practice06/idkey/
docker exec -it postrelational-iris iris session iris -U USER
```

Run the following in the IRIS terminal, checking compilation and
execution at each step:

```objectscript
Set sc=$SYSTEM.OBJ.LoadDir("/tmp/practice06/src","ck")
Set sc=##class(IoT.Practice06).Run()
Set sc=$SYSTEM.OBJ.LoadDir("/tmp/practice06/idkey","ck")
Set sc=##class(IoTKey.Practice04).Run()
ZWRITE ^IoT.DeviceHubD
ZWRITE ^IoTKey.DeviceHubD
```

The original storage should contain numeric ID subscripts and an ID counter;
the isolated IdKey storage should use hub codes as primary subscripts.
Use the Show command printed by the isolated script to reopen those hubs.

Complexity: the COS query traverses the hub records and their device
relationships; with H hubs and D related devices, its application-level
traversal is O(H+D), excluding storage lookup costs. SQL query costs
depend on the execution plan and indexes. Actual compilation and results
must be verified in the IRIS container.
