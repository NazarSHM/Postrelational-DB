Class IoT.DeviceHub Extends %Persistent
{
Property Code As %String [ Required ];

Property Name As %String [ Required ];

Relationship Devices As IoT.Device [ Cardinality = many, Inverse = Hub ];

Index CodeIdx On Code [ Unique ];
}
