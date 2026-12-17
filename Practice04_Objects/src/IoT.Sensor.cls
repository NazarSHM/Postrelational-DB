Class IoT.Sensor Extends IoT.Device
{
Property Unit As %String [ Required ];

Property CalibrationOffset As %Decimal(SCALE = 2);

Property Thresholds As array Of %Decimal(SCALE = 2);

Relationship Readings As IoT.Reading [ Cardinality = children, Inverse = Sensor ];
}
