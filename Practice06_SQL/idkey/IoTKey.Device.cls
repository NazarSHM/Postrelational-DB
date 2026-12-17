Class IoTKey.Device Extends %Persistent [ Abstract ]
{
Property SerialNumber As %String [ Required ];

Property Name As %String [ Required ];

Property IsOnline As %Boolean;

Property Location As IoTKey.Location;

Property Tags As list Of %String;

Relationship Hub As IoTKey.DeviceHub [ Cardinality = one, Inverse = Devices ];
}
