Class IoTKey.DeviceHub Extends %Persistent
{
Property Code As %String [ Required ];

Property Name As %String [ Required ];

Relationship Devices As IoTKey.Device [ Cardinality = many, Inverse = Hub ];

Index CodeIdx On Code [ IdKey ];
}
