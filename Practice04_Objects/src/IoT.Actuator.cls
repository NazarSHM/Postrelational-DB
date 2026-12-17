Class IoT.Actuator Extends IoT.Device
{
Property PowerWatts As %Integer(MINVAL = 1, MAXVAL = 5000);

Property IsActive As %Boolean;

Property ControlSensor As IoT.Sensor;

Property Manual As %Stream.GlobalCharacter;
}
