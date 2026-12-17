Class Practice02.Globals Extends %RegisteredObject
{

/// Read a sensor measurement and store it in two list formats.
ClassMethod Run()
{
    Write !,"Practice 2 - IoT readings (Globals and Lists)",!
    Read !,"Device ID (positive integer): ",deviceId
    Read !,"Date (YYYY-MM-DD): ",dateText
    Read !,"Reading ID (positive integer): ",readingId
    Read !,"Sensor type: ",sensorType
    Read !,"Measured value: ",value
    Read !,"Unit: ",unit

    // Validate the input before writing persistent data.
    If (deviceId'?1.N)!(+deviceId<1)!(readingId'?1.N)!(+readingId<1) {
        Write !,"Invalid device or reading ID.",!
        Quit
    }
    If dateText'?4N1"-"2N1"-"2N {
        Write !,"Date must use YYYY-MM-DD.",!
        Quit
    }
    Set validDate=1
    Try {
        Set dayNumber=$ZDATEH(dateText,3)
        Set dateKey=$ZDATE(dayNumber,3)
        If dateKey'=dateText { Set validDate=0 }
    } Catch exception {
        Set validDate=0
    }
    If 'validDate {
        Write !,"Invalid calendar date.",!
        Quit
    }
    If (sensorType="")!(unit="")!(sensorType["|")!(unit["|") {
        Write !,"Sensor type and unit must be nonempty and cannot contain |.",!
        Quit
    }
    Set validNumber=(value?1.N)!(value?1.N1"."1.N)!(value?1"-"1.N)!(value?1"-"1.N1"."1.N)
    If 'validNumber {
        Write !,"Measured value must be an integer or decimal number.",!
        Quit
    }

    Set deviceId=+deviceId,readingId=+readingId,value=+value

    // Four subscripts: numeric device ID, ISO calendar date,
    // numeric reading ID and a string identifying the list format.
    // The branch check prevents accidental replacement of a measurement.
    If $DATA(^Practice02Readings(deviceId,dateKey,readingId)) {
        Write !,"This reading ID already exists for the selected device and date.",!
        Do ..Show(deviceId,dateKey,readingId)
        Quit
    }

    // String list and system list. The format strings are fixed schema keys.
    Set ^Practice02Readings(deviceId,dateKey,readingId,"text")=sensorType_"|"_value_"|"_unit
    Set ^Practice02Readings(deviceId,dateKey,readingId,"system")=$LISTBUILD(sensorType,value,unit)

    Write !,"Measurement saved.",!
    Do ..Show(deviceId,dateKey,readingId)
}

/// Demonstrate array functions and list functions on stored measurements.
ClassMethod Show(deviceId, dateKey, readingId)
{
    Set textList=$GET(^Practice02Readings(deviceId,dateKey,readingId,"text"))
    Set systemList=$GET(^Practice02Readings(deviceId,dateKey,readingId,"system"))

    Write !,"--- Array functions ---",!
    Write "$GET: ",textList,!
    Write "$DATA (text node): ",$DATA(^Practice02Readings(deviceId,dateKey,readingId,"text")),!
    Write "$DATA (parent): ",$DATA(^Practice02Readings(deviceId,dateKey,readingId)),!

    Write !,"$ORDER - device IDs:",!
    Set id=""
    For {
        Set id=$ORDER(^Practice02Readings(id))
        Quit:id=""
        Write id,!
    }

    Write !,"$QUERY - all nodes:",!
    Set ref=$NAME(^Practice02Readings)
    For {
        Set ref=$QUERY(@ref)
        Quit:ref=""
        Set stored=@ref
        If $QSUBSCRIPT(ref,4)="system" {
            Write ref," = ",$LISTTOSTRING(stored,"|"),!
        } Else {
            Write ref," = ",stored,!
        }
    }

    Write !,"--- List functions ---",!
    Write "$PIECE (text reading): ",$PIECE(textList,"|",2),!
    Write "$LENGTH (text elements): ",$LENGTH(textList,"|"),!
    If $LISTVALID(systemList) {
        Write "$LIST (system reading): ",$LIST(systemList,2),!
        Write "$LISTLENGTH (system elements): ",$LISTLENGTH(systemList),!
    }
    Write !
}

}
