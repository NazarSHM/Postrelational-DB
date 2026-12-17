Class IoT.Location Extends %SerialObject
{
Property Building As %String [ Required ];

Property Room As %String;

/// A serial object has no independent extent; query its owning devices.
Query ByBuilding(building As %String) As %SQLQuery(CONTAINID = 0) [ SqlProc ]
{
    SELECT SerialNumber, Location_Building, Location_Room
    FROM IoT.Device
    WHERE Location_Building = :building
    ORDER BY SerialNumber
}
}
