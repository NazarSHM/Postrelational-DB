Class IoT.Device Extends %Persistent [ Abstract ]
{
Property SerialNumber As %String [ Required ];

Property Name As %String [ Required ];

Property IsOnline As %Boolean;

Property Location As IoT.Location;

Property Tags As list Of %String;

Relationship Hub As IoT.DeviceHub [ Cardinality = one, Inverse = Devices ];

Query OnlineDevices() As %SQLQuery [ SqlProc ]
{
    SELECT ID, SerialNumber, Name, IsOnline
    FROM IoT.Device
    WHERE IsOnline = 1
    ORDER BY ID
}
}
