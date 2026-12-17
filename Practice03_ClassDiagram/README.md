# Practice 03 — Class diagram

Subject area: IoT device management (continuation of Practices 01 and 02).
The diagram describes the planned InterSystems IRIS object model. No class implementation or database execution is required for this practice.

![IoT class diagram](IoT_ClassDiagram.svg)

## Classes

- `IoT.DeviceHub` — hub that groups independently stored devices.
- `IoT.Device` — abstract persistent superclass for devices.
- `IoT.Sensor` — measures values, stores threshold settings and owns readings.
- `IoT.Actuator` — switches equipment, can reference a control sensor and stores a text manual.
- `IoT.Location` — embedded serial object describing the location of a device.
- `IoT.Reading` — measurement belonging to a sensor.

## Assignment checklist

| Requirement | Diagram element |
|---|---|
| Abstract inheritance | Sensor and Actuator extend Device |
| Literal properties | Device.Name, Device.IsOnline, Reading.Value |
| Object reference | Actuator.ControlSensor |
| Embedded object | Device.Location (%SerialObject) |
| List | Device.Tags (list of %String) |
| Array | Sensor.Thresholds (array of %Decimal, with named keys such as warning and critical) |
| Character/binary stream | Actuator.Manual (%Stream.GlobalCharacter) |
| One-many relationship | DeviceHub.Devices ↔ Device.Hub (many/one) |
| Parent-children relationship | Sensor.Readings ↔ Reading.Sensor (children/parent) |
| Required property | DeviceHub.Code |
| Unique property | DeviceHub.Code via unique index CodeIdx |
| Value constraints | Actuator.PowerWatts: MINVAL=1, MAXVAL=5000 |

The hub-device relationship is independent; readings, in contrast, depend on their owning sensor. The embedded location has no independent persistent object ID.

## Open the editable diagram

Download `IoT_ClassDiagram.drawio` and open it in [diagrams.net](https://app.diagrams.net/) using **File → Open From → Device**. The SVG file is a preview of the same model.
