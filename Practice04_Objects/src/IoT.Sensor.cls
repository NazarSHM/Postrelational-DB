Class IoT.Sensor Extends IoT.Device
{
Property Unit As %String [ Required ];

Property CalibrationOffset As %Decimal;

Property Thresholds As array Of %Decimal;

Relationship Readings As IoT.Reading [ Cardinality = children, Inverse = Sensor ];
}
