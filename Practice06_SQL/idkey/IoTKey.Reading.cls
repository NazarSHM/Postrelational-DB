Class IoTKey.Reading Extends %Persistent
{
Property MeasuredAt As %TimeStamp [ Required ];

Property Value As %Decimal(SCALE = 2) [ Required ];

Relationship Sensor As IoTKey.Sensor [ Cardinality = parent, Inverse = Readings ];
}
