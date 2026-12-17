Class IoTKey.Practice04 Extends %RegisteredObject
{

/// Create one complete batch of IoT objects, without deleting previous data.
ClassMethod Run() As %Status
{
    Set sc=1, level=$TLEVEL
    Set batch=$Increment(^Practice06KeyDemoSequence)
    Set prefix="P04-"_batch

    Try {
        TSTART

        Set hub1=##class(IoTKey.DeviceHub).%New()
        Set hub1.Code=prefix_"-HOME", hub1.Name="Home hub"
        Do ..Check(hub1.%Save())

        Set hub2=##class(IoTKey.DeviceHub).%New()
        Set hub2.Code=prefix_"-GREEN", hub2.Name="Greenhouse hub"
        Do ..Check(hub2.%Save())

        Set sensor1=##class(IoTKey.Sensor).%New()
        Do ..InitDevice(sensor1,hub1,prefix_"-S01","Room temperature sensor","Home Lab","101","temperature","indoor")
        Set sensor1.Unit="C", sensor1.CalibrationOffset=0.2
        Do ..Check(sensor1.Thresholds.SetAt(28,"warning"))
        Do ..Check(sensor1.Thresholds.SetAt(32,"critical"))
        Do ..AddReading(sensor1,"2026-12-17 10:00:00",23.5)
        Do ..AddReading(sensor1,"2026-12-17 10:05:00",24.2)
        Do ..Check(sensor1.%Save())

        Set sensor2=##class(IoTKey.Sensor).%New()
        Do ..InitDevice(sensor2,hub2,prefix_"-S02","Air humidity sensor","Greenhouse","201","humidity","indoor")
        Set sensor2.Unit="%RH", sensor2.CalibrationOffset=-0.5
        Do ..Check(sensor2.Thresholds.SetAt(45,"warning"))
        Do ..Check(sensor2.Thresholds.SetAt(30,"critical"))
        Do ..AddReading(sensor2,"2026-12-17 10:00:00",58.2)
        Do ..AddReading(sensor2,"2026-12-17 10:05:00",54.7)
        Do ..Check(sensor2.%Save())

        Set actuator1=##class(IoTKey.Actuator).%New()
        Do ..InitDevice(actuator1,hub1,prefix_"-A01","Ventilation fan","Home Lab","101","ventilation","power")
        Set actuator1.PowerWatts=60, actuator1.IsActive=0
        Set actuator1.ControlSensor=sensor1
        Set actuator1.Manual=##class(%Stream.GlobalCharacter).%New()
        Do ..Check(actuator1.Manual.Write("Turn on ventilation when room temperature exceeds the warning threshold."))
        Do ..Check(actuator1.%Save())

        Set actuator2=##class(IoTKey.Actuator).%New()
        Do ..InitDevice(actuator2,hub2,prefix_"-A02","Humidifier","Greenhouse","201","humidity","power")
        Set actuator2.PowerWatts=120, actuator2.IsActive=0
        Set actuator2.ControlSensor=sensor2
        Set actuator2.Manual=##class(%Stream.GlobalCharacter).%New()
        Do ..Check(actuator2.Manual.Write("Turn on humidification when air humidity falls below the warning threshold."))
        Do ..Check(actuator2.%Save())

        Set id1=hub1.%Id(), id2=hub2.%Id()
        TCOMMIT
    } Catch ex {
        While $TLEVEL>level {
            TROLLBACK 1
        }
        Set sc=ex.AsStatus()
    }

    If $SYSTEM.Status.IsError(sc) {
        Do $SYSTEM.Status.DisplayError(sc)
        Quit sc
    }

    Write !,"Practice 4 - IoT objects",!
    Write "Saved batch: ",batch,!
    Write "Created: 2 hubs, 2 sensors, 2 actuators, 4 embedded locations, 4 readings.",!
    Write "Hub IDs: ",id1,", ",id2,!
    Write "To reopen from another session: Do ##class(IoTKey.Practice04).Show(""",id1,""",""",id2,""")",!
    Quit 1
}

/// Assign every inherited device property, including an independently created embedded location.
ClassMethod InitDevice(device As IoTKey.Device, hub As IoTKey.DeviceHub, serial As %String, name As %String, building As %String, room As %String, tag1 As %String, tag2 As %String)
{
    Set device.SerialNumber=serial, device.Name=name, device.IsOnline=1
    Set device.Hub=hub

    Set device.Location=##class(IoTKey.Location).%New()
    Set device.Location.Building=building, device.Location.Room=room
    Do ..Check(device.Tags.Insert(tag1))
    Do ..Check(device.Tags.Insert(tag2))
}

/// The inverse Sensor property is set by the children relationship.
ClassMethod AddReading(sensor As IoTKey.Sensor, timestamp As %TimeStamp, measuredValue As %Decimal)
{
    Set reading=##class(IoTKey.Reading).%New()
    Set reading.MeasuredAt=timestamp, reading.Value=measuredValue
    Do ..Check(sensor.Readings.Insert(reading))
}

/// Read both saved hubs from their persistent IDs and display every related object.
ClassMethod Show(id1 As %String, id2 As %String) As %Status
{
    Set sc=1
    Try {
        Write !,"--- Reopened objects ---",!
        Do ..ShowHub(id1)
        Do ..ShowHub(id2)
        Write !,"Readback finished.",!
    } Catch ex {
        Set sc=ex.AsStatus()
        Do $SYSTEM.Status.DisplayError(sc)
    }
    Quit sc
}

ClassMethod ShowHub(id As %String)
{
    Set hub=##class(IoTKey.DeviceHub).%OpenId(id,0,.sc)
    Do ..Check(sc)
    If '$IsObject(hub) {
        Throw ##class(%Exception.General).%New("Hub not found: "_id,999)
    }

    Write !,"HUB ",hub.%Id()," | ",hub.Code," | ",hub.Name,!
    Write "  Devices: ",hub.Devices.Count(),!
    Set deviceKey=""
    For {
        Set device=hub.Devices.GetNext(.deviceKey)
        Quit:deviceKey=""
        Write "  ",device.SerialNumber," | ",device.Name," | ID=",device.%Id(),!
        Write "    Online: ",device.IsOnline," | Hub: ",device.Hub.Code,!
        Write "    Location: ",device.Location.Building,", room ",device.Location.Room,!
        Write "    Tags: "
        For i=1:1:device.Tags.Count() {
            Write $Select(i>1:", ",1:""),device.Tags.GetAt(i)
        }
        Write !
        If device.%IsA("IoTKey.Sensor") {
            Write "    Unit: ",device.Unit," | Offset: ",device.CalibrationOffset,!
            Write "    Thresholds: warning=",device.Thresholds.GetAt("warning"),", critical=",device.Thresholds.GetAt("critical"),!
            Write "    Readings: ",device.Readings.Count(),!
            Set readingKey=""
            For {
                Set reading=device.Readings.GetNext(.readingKey)
                Quit:readingKey=""
                Write "      ID=",reading.%Id()," | ",reading.MeasuredAt," | ",reading.Value," ",device.Unit,!
            }
        } ElseIf device.%IsA("IoTKey.Actuator") {
            Write "    Power: ",device.PowerWatts," W | Active: ",device.IsActive,!
            Write "    Control sensor: ",device.ControlSensor.SerialNumber,!
            Do device.Manual.Rewind()
            Write "    Manual: ",device.Manual.Read(),!
        }
    }
}

ClassMethod Check(sc As %Status)
{
    If $SYSTEM.Status.IsError(sc) {
        Throw ##class(%Exception.StatusException).CreateFromStatus(sc)
    }
}

}
