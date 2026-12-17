# Practice 07 — Document model

This practice uses the IoT class diagram from Practice 03 and native InterSystems IRIS DocDB. The separate `IoTDocs` package stores documents without changing the persistent classes or data from Practices 04–06.

## Collections and relationships

| Collection | Documents | Natural key |
|---|---:|---|
| `IoTDocs.Hub` | 4 | `Code` |
| `IoTDocs.Sensor` | 4 | `SerialNumber` |
| `IoTDocs.Actuator` | 4 | `SerialNumber` |

- **Embedded built-in object:** each device document contains a nested `Location` object.
- **Embedded parent–children:** each sensor document contains a `Readings` array with two measurements; readings do not have a separate collection.
- **Normalized one–many:** devices retain `HubCode`, referring to the independently stored hub's `Code` (the inverse Devices collection is not duplicated).
- **Normalized object reference:** each actuator stores `ControlSensorSerialNumber`, referring to a sensor's `SerialNumber`.
- Common properties of the abstract Device class appear in the sensor and actuator documents. Tags are arrays, thresholds are embedded maps; the Manual stream is omitted as required by the lecture.

DocDB creates a unique indexed projection of each collection's natural key. Its own numeric document IDs are distinct from these logical reference keys. Run uses `%FindDocuments` to find the system document ID by the unique natural key. It calls `%SaveDocument(doc)` for new documents and `%SaveDocument(doc,id)` for existing documents, so re-running it does not duplicate rows. Normalized references are checked explicitly by looking up the referenced documents; they are not automatically enforced foreign keys.

The program prints every saved JSON document read back by its key and checks that the collection counts match. Expected totals: 12 documents, 8 hub references, 4 control-sensor references, 8 embedded locations, 8 embedded readings.

## Running

In PowerShell, from the Practice07_Documents directory:

```powershell
docker start postrelational-iris
docker exec postrelational-iris mkdir -p /tmp/practice07
docker cp .\src\. postrelational-iris:/tmp/practice07/
docker exec -it postrelational-iris iris session iris -U USER
```

In the IRIS terminal:

```objectscript
Set sc=$SYSTEM.OBJ.LoadDir("/tmp/practice07","ck")
Set sc=##class(IoT.Practice07).Run()
```

To print all documents including DocDB system metadata (optional):

```objectscript
Set db=##class(%DocDB.Database).%GetDatabase("IoTDocs.Sensor")
Write db.%FindDocuments().%ToJSON(),!
```

Application-level insertion, readback and relationship checks iterate the documents once, O(N) calls for N documents; actual runtime depends on indexed lookups, JSON size and storage costs. Compilation and execution must be verified in the IRIS instance.
