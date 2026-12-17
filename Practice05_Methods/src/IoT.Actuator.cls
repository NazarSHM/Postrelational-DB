Class IoT.Actuator Extends IoT.Device
{
Property PowerWatts As %Integer(MINVAL = 1, MAXVAL = 5000);

Property IsActive As %Boolean;

Property ControlSensor As IoT.Sensor;

Property Manual As %Stream.GlobalCharacter;

/// Estimated electrical power based on the configured rating and state.
Property CurrentPower As %Integer [ Calculated, Transient ];

/// Compute the result each time the property is read.
Method CurrentPowerGet() As %Integer
{
    Quit $Select(..IsActive:+..PowerWatts,1:0)
}
}
