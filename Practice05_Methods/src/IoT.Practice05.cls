Class IoT.Practice05 Extends %RegisteredObject
{

/// Create count hubs with one sensor, one actuator, and two readings each.
/// All fields are populated; previous data are not removed.
ClassMethod Generate(count As %Integer = 3) As %Status
{
    If (count<1)!(count>50) {
        Write "Batch size must be between 1 and 50.",!
        Quit $SYSTEM.Status.Error(5001,"Invalid batch size")
    }
    Set sc=1, level=$TLEVEL
    Set batch=$Increment(^Practice05DemoSequence)
    Set prefix="P05-"_batch
    Set today=$ZDate(+$Horolog,3)
    Set stamp1=today_" 10:00:00", stamp2=today_" 10:05:00"
    Try {
        TSTART
        For i=1:1:count {
            Set key=prefix_"-"_i
            Set temperature=i#2
            Set unit=$Select(temperature:"C",1:"%RH")
            Set zone=$Select(temperature:"Home Lab",1:"Greenhouse")
            Set room=100+i
            Set hub=..NewHub(key,"IoT hub "_i)
            Do ..Check(hub.%Save())
            Set sensor=..NewSensor(hub,key_"-S",unit,zone,room)
            Set sensor.CalibrationOffset=($Random(11)-5)/10
            If temperature {
                Set value1=20+($Random(91)/10), value2=20+($Random(91)/10)
            } Else {
                Set value1=45+($Random(201)/10), value2=45+($Random(201)/10)
            }
            Do ..AddReading(sensor,stamp1,value1)
            Do ..AddReading(sensor,stamp2,value2)
            Do ..Check(sensor.%Save())

            Set actuator=..NewActuator(hub,key_"-A",sensor,zone,room)
            Set actuator.PowerWatts=50+$Random(101), actuator.IsActive=temperature
            Do ..Check(actuator.%Save())

            Set result(i)=hub.%Id()_" | "_hub.Code_" | "_sensor.Unit_" | "_value1_", "_value2_" | rated: "_actuator.PowerWatts_" W | current: "_actuator.CurrentPower_" W"
        }
        TCOMMIT
    } Catch ex {
        Do ..Rollback(level)
        Set sc=ex.AsStatus()
    }

    If $SYSTEM.Status.IsError(sc) {
        Do $SYSTEM.Status.DisplayError(sc)
        Quit sc
    }
    Write !,"Practice 5 - automatic generation",!
    Write "Saved batch: ",batch,!
    Write "Created hubs: ",count,!
    Write "Created sensors: ",count,!
    Write "Created actuators: ",count,!
    Write "Created embedded locations: ",2*count,!
    Write "Created readings: ",2*count,!
    For i=1:1:count {
        Write result(i),!
    }
    Write "Generation finished.",!
    Quit 1
}

/// Helpers are also used by the independent unit-test fixtures.
ClassMethod NewHub(code As %String, name As %String) As IoT.DeviceHub
{
    Set hub=##class(IoT.DeviceHub).%New()
    Set hub.Code=code, hub.Name=name
    Quit hub
}

ClassMethod InitDevice(device As IoT.Device, hub As IoT.DeviceHub, serial As %String, name As %String, zone As %String, room As %String, tag As %String)
{
    Set device.SerialNumber=serial, device.Name=name, device.IsOnline=1
    Set device.Hub=hub
    Set device.Location=##class(IoT.Location).%New()
    Set device.Location.Building=zone, device.Location.Room=room
    Do ..Check(device.Tags.Insert(tag))
    Do ..Check(device.Tags.Insert("generated"))
}

ClassMethod NewSensor(hub As IoT.DeviceHub, serial As %String, unit As %String, zone As %String, room As %String) As IoT.Sensor
{
    Set sensor=##class(IoT.Sensor).%New()
    Set temperature=(unit="C")
    Do ..InitDevice(sensor,hub,serial,$Select(temperature:"Temperature sensor",1:"Humidity sensor"),zone,room,$Select(temperature:"temperature",1:"humidity"))
    Set sensor.Unit=unit, sensor.CalibrationOffset=0
    Do ..Check(sensor.Thresholds.SetAt($Select(temperature:28,1:45),"warning"))
    Do ..Check(sensor.Thresholds.SetAt($Select(temperature:32,1:30),"critical"))
    Quit sensor
}

ClassMethod NewActuator(hub As IoT.DeviceHub, serial As %String, sensor As IoT.Sensor, zone As %String, room As %String) As IoT.Actuator
{
    Set actuator=##class(IoT.Actuator).%New()
    Set temperature=(sensor.Unit="C")
    Do ..InitDevice(actuator,hub,serial,$Select(temperature:"Ventilation fan",1:"Humidifier"),zone,room,"power")
    Set actuator.PowerWatts=100, actuator.IsActive=0
    Set actuator.ControlSensor=sensor
    Set actuator.Manual=##class(%Stream.GlobalCharacter).%New()
    Do ..Check(actuator.Manual.Write($Select(temperature:"Enable the fan above the warning temperature.",1:"Enable the humidifier below the warning humidity.")))
    Quit actuator
}

ClassMethod AddReading(sensor As IoT.Sensor, stamp As %TimeStamp, measuredValue As %Decimal) As IoT.Reading
{
    Set reading=##class(IoT.Reading).%New()
    Set reading.MeasuredAt=stamp, reading.Value=measuredValue
    Do ..Check(sensor.Readings.Insert(reading))
    Quit reading
}

ClassMethod Check(sc As %Status)
{
    If $SYSTEM.Status.IsError(sc) {
        Throw ##class(%Exception.StatusException).CreateFromStatus(sc)
    }
}

/// Roll back only transactions started by this operation.
ClassMethod Rollback(level As %Integer)
{
    While $TLEVEL>level {
        TROLLBACK 1
    }
}
}
