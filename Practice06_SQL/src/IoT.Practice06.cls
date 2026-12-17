Class IoT.Practice06 Extends %RegisteredObject
{

/// Run all read-only SQL examples and the reversible trigger demonstration.
ClassMethod Run() As %Status
{
    Set sc=1
    Try {
        Write !,"Practice 6 - class queries",!
        Do ..ShowQuery("IoT.DeviceHub","HubInventory",4)
        Do ..ShowQuery("IoT.Device","OnlineDevices",4)
        Do ..ShowQuery("IoT.Location","ByBuilding",3,"Home Lab",1)
        Do ..ShowQuery("IoT.Sensor","ByUnit",4,"C",1)
        Do ..ShowQuery("IoT.Actuator","ByPower",4,100,1)
        Do ..ShowQuery("IoT.Reading","AllReadings",4)
        Do ..DynamicJoin()
        Do ..EmbeddedCount()
        Do ..EmbeddedCursor()
        Do ..TriggerDemo()
        Write !,"SQL demonstrations finished.",!
    } Catch ex {
        Set sc=ex.AsStatus()
        Do $SYSTEM.Status.DisplayError(sc)
    }
    Quit sc
}

/// Prepare and execute a class query, including the custom COS query.
ClassMethod ShowQuery(className As %String, queryName As %String, columns As %Integer, arg As %String = "", hasArg As %Boolean = 0)
{
    Write !,className,".",queryName
    If hasArg Write "(",arg,")"
    Write !
    Set stmt=##class(%SQL.Statement).%New()
    Do ..Check(stmt.%PrepareClassQuery(className,queryName))
    If hasArg {
        Set result=stmt.%Execute(arg)
    } Else {
        Set result=stmt.%Execute()
    }
    Do ..PrintRows(result,columns)
}

/// Dynamic SQL with a bound parameter and an implicit arrow join.
ClassMethod DynamicJoin()
{
    Write !,"--- Dynamic SQL: device -> hub ---",!
    Set stmt=##class(%SQL.Statement).%New()
    Set sql="SELECT SerialNumber, Name, Hub->Name AS HubName FROM IoT.Device WHERE IsOnline = ? ORDER BY ID"
    Do ..Check(stmt.%Prepare(sql))
    Set result=stmt.%Execute(1)
    Do ..PrintRows(result,3)
}

/// A simple embedded SQL statement (one scalar row).
ClassMethod EmbeddedCount()
{
    Write !,"--- Embedded SQL: count online devices ---",!
    &sql(SELECT COUNT(*) INTO :total FROM IoT.Device WHERE IsOnline = 1)
    Do ..CheckSQL(SQLCODE,$Get(%msg))
    Write "Online devices: ",total,!
}

/// Embedded SQL cursor. Save FETCH status before closing the cursor.
ClassMethod EmbeddedCursor()
{
    Write !,"--- Embedded SQL cursor: sensor list ---",!
    &sql(DECLARE P06Sensors CURSOR FOR
        SELECT SerialNumber, Unit, CalibrationOffset
        INTO :serial, :unit, :offset
        FROM IoT.Sensor ORDER BY ID)
    &sql(OPEN P06Sensors)
    Do ..CheckSQL(SQLCODE,$Get(%msg))
    For {
        &sql(FETCH P06Sensors)
        Quit:SQLCODE'=0
        Write serial," | ",unit," | offset=",offset,!
    }
    Set fetchCode=SQLCODE, fetchMessage=$Get(%msg)
    &sql(CLOSE P06Sensors)
    Do ..CheckSQL(SQLCODE,$Get(%msg))
    If fetchCode<0 Do ..CheckSQL(fetchCode,fetchMessage)
}

/// Fire the AFTER UPDATE trigger on one P05 actuator, then restore its original state.
ClassMethod TriggerDemo()
{
    Write !,"--- AFTER UPDATE trigger ---",!
    &sql(SELECT TOP 1 ID, IsActive INTO :id, :oldState
        FROM IoT.Actuator
        WHERE SerialNumber %STARTSWITH 'P05-'
        ORDER BY ID)
    If SQLCODE=100 {
        Throw ##class(%Exception.General).%New("Run Practice 5 Generate first",999)
    }
    Do ..CheckSQL(SQLCODE,$Get(%msg))
    Set newState=1-oldState, level=$TLEVEL
    Set previous=$Get(^Practice06PowerAudit,0)
    Try {
        TSTART
        &sql(UPDATE IoT.Actuator SET IsActive = :newState WHERE ID = :id)
        Do ..CheckSQL(SQLCODE,$Get(%msg))
        Set auditId=$Get(^Practice06PowerAudit,0)
        If auditId'>previous {
            Throw ##class(%Exception.General).%New("Trigger did not create an audit record",999)
        }
        Set row=^Practice06PowerAudit(auditId)
        If ($ListGet(row,1)'=id)!($ListGet(row,4)'=newState) {
            Throw ##class(%Exception.General).%New("Unexpected audit data",999)
        }
        &sql(UPDATE IoT.Actuator SET IsActive = :oldState WHERE ID = :id)
        Do ..CheckSQL(SQLCODE,$Get(%msg))
        TCOMMIT
    } Catch ex {
        While $TLEVEL>level {
            TROLLBACK 1
        }
        Throw ex
    }
    Write "Audit ID: ",auditId," | actuator: ",$ListGet(row,2),!
    Write "Old state: ",$ListGet(row,3)," | new state: ",$ListGet(row,4),!
    Write "Original state restored: ",oldState,!
}

ClassMethod PrintRows(result As %SQL.StatementResult, columns As %Integer)
{
    Do ..CheckSQL(result.%SQLCODE,result.%Message)
    Set count=0
    While result.%Next() {
        For col=1:1:columns {
            Write $Select(col>1:" | ",1:""),result.%GetData(col)
        }
        Write !
        Set count=count+1
    }
    Do ..CheckSQL(result.%SQLCODE,result.%Message)
    Write "Rows: ",count,!
}

ClassMethod Check(sc As %Status)
{
    If $SYSTEM.Status.IsError(sc) {
        Throw ##class(%Exception.StatusException).CreateFromStatus(sc)
    }
}

ClassMethod CheckSQL(sqlCode As %Integer, msg As %String)
{
    If sqlCode<0 {
        Throw ##class(%Exception.General).%New("SQLCODE="_sqlCode_": "_msg,999)
    }
}
}
