Class IoT.Reading Extends %Persistent
{
Property MeasuredAt As %TimeStamp [ Required ];

Property Value As %Decimal [ Required ];

Relationship Sensor As IoT.Sensor [ Cardinality = parent, Inverse = Readings ];
}
