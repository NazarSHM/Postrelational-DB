Class IoT.Reading Extends %Persistent
{
Property MeasuredAt As %TimeStamp [ Required ];

Property Value As %Decimal(SCALE = 2) [ Required ];

Relationship Sensor As IoT.Sensor [ Cardinality = parent, Inverse = Readings ];
}
