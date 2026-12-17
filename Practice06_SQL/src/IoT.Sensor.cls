Class IoT.Sensor Extends IoT.Device
{
Property Unit As %String [ Required ];

Property CalibrationOffset As %Decimal(SCALE = 2);

Property Thresholds As array Of %Decimal(SCALE = 2);

Relationship Readings As IoT.Reading [ Cardinality = children, Inverse = Sensor ];

Query ByUnit(unit As %String) As %SQLQuery [ SqlProc ]
{
    SELECT ID, SerialNumber, Unit, CalibrationOffset
    FROM IoT.Sensor
    WHERE Unit = :unit
    ORDER BY ID
}
}
