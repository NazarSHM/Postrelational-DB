Class IoTKey.Actuator Extends IoTKey.Device
{
Property PowerWatts As %Integer(MINVAL = 1, MAXVAL = 5000);

Property IsActive As %Boolean;

Property ControlSensor As IoTKey.Sensor;

Property Manual As %Stream.GlobalCharacter;
}
