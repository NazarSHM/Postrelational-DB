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

Query ByPower(minPower As %Integer) As %SQLQuery [ SqlProc ]
{
    SELECT ID, SerialNumber, PowerWatts, IsActive
    FROM IoT.Actuator
    WHERE PowerWatts >= :minPower
    ORDER BY PowerWatts
}

/// Record changes of the active flag made through SQL UPDATE.
Trigger PowerStateAudit [ Event = UPDATE, Foreach = row, Time = AFTER ]
{
    If {IsActive*C} {
        Set auditId=$Increment(^Practice06PowerAudit)
        Set ^Practice06PowerAudit(auditId)=$ListBuild({ID},{SerialNumber},{IsActive*O},{IsActive*N},$ZDateTime($Horolog,3,1))
    }
}
}
