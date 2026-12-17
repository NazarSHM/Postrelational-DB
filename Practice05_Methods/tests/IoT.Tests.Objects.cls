Class IoT.Tests.Objects Extends %UnitTest.TestCase
{

/// Each fixture uses an independent code. Assertions are logged AFTER rollback,
/// so the rollback cannot remove the test framework's assertion records.
Method TestCreation()
{
    Set level=$TLEVEL, code=..NextCode()
    Try {
        TSTART
        Set hub=##class(IoT.Practice05).NewHub(code,"Test hub")
        Set sc=hub.%Save()
        Do ##class(IoT.Practice05).Check(sc)
        Set id=hub.%Id(), exists=##class(IoT.DeviceHub).%ExistsId(id)
        Set hub=""
        Set reopened=##class(IoT.DeviceHub).%OpenId(id)
        Set actualCode=reopened.Code, actualName=reopened.Name
        Set reopened=""
    } Catch ex {
        Do ##class(IoT.Practice05).Rollback(level)
        Throw ex
    }
    Do ##class(IoT.Practice05).Rollback(level)
    Do $$$AssertStatusOK(sc,"Creation: valid hub saved")
    Do $$$AssertTrue(exists,"Creation: saved object exists")
    Do $$$AssertEquals(actualCode,code,"Creation: code reopened correctly")
    Do $$$AssertEquals(actualName,"Test hub","Creation: name reopened correctly")
    Do $$$AssertTrue('##class(IoT.DeviceHub).%ExistsId(id),"Test fixture was rolled back")
}

/// The calculated getter responds to state and rating changes immediately.
Method TestComputedPower()
{
    Set actuator=##class(IoT.Actuator).%New()
    Set actuator.PowerWatts=100, actuator.IsActive=0
    Do $$$AssertEquals(actuator.CurrentPower,0,"Inactive actuator draws 0 W")
    Set actuator.IsActive=1
    Do $$$AssertEquals(actuator.CurrentPower,100,"Active actuator draws rated 100 W")
    Set actuator.PowerWatts=150
    Do $$$AssertEquals(actuator.CurrentPower,150,"Getter recomputes when rating changes")
    Set actuator.IsActive=0
    Do $$$AssertEquals(actuator.CurrentPower,0,"Getter recomputes when state changes")
}

Method TestUniqueCode()
{
    Set level=$TLEVEL, code=..NextCode()
    Try {
        TSTART
        Set first=##class(IoT.Practice05).NewHub(code,"First hub")
        Set scFirst=first.%Save()
        Do ##class(IoT.Practice05).Check(scFirst)
        Set duplicate=##class(IoT.Practice05).NewHub(code,"Duplicate hub")
        Set scDuplicate=duplicate.%Save()
        Set duplicate="", first=""
    } Catch ex {
        Do ##class(IoT.Practice05).Rollback(level)
        Throw ex
    }
    Do ##class(IoT.Practice05).Rollback(level)
    Do $$$AssertStatusOK(scFirst,"Unique: first code accepted")
    Do $$$AssertStatusNotOK(scDuplicate,"Unique: duplicate code rejected")
}

Method TestRequiredFields()
{
    Set level=$TLEVEL, code=..NextCode()
    Try {
        TSTART
        Set noCode=##class(IoT.DeviceHub).%New()
        Set noCode.Name="Hub without code"
        Set scCode=noCode.%Save()
        Set noName=##class(IoT.DeviceHub).%New()
        Set noName.Code=code
        Set scName=noName.%Save()
        Set noCode="", noName=""
    } Catch ex {
        Do ##class(IoT.Practice05).Rollback(level)
        Throw ex
    }
    Do ##class(IoT.Practice05).Rollback(level)
    Do $$$AssertStatusNotOK(scCode,"Required: missing Code rejected")
    Do $$$AssertStatusNotOK(scName,"Required: missing Name rejected")
}

Method TestPowerLimits()
{
    Set level=$TLEVEL, code=..NextCode()
    Try {
        TSTART
        For i=1:1:4 {
            Set actuator=##class(IoT.Actuator).%New()
            Set actuator.SerialNumber=code_"-A"_i, actuator.Name="Power test actuator"
            Set actuator.IsOnline=1, actuator.IsActive=0
            // Populate the required embedded location so only PowerWatts varies.
            Set actuator.Location=##class(IoT.Location).%New()
            Set actuator.Location.Building="Test Lab", actuator.Location.Room="1"
            Set actuator.PowerWatts=$Piece("0,5001,1,5000",",",i)
            Set status(i)=actuator.%Save()
            Set actuator=""
        }
    } Catch ex {
        Do ##class(IoT.Practice05).Rollback(level)
        Throw ex
    }
    Do ##class(IoT.Practice05).Rollback(level)
    Do $$$AssertStatusNotOK(status(1),"Constraint: 0 W rejected")
    Do $$$AssertStatusNotOK(status(2),"Constraint: 5001 W rejected")
    Do $$$AssertStatusOK(status(3),"Constraint: lower boundary 1 W accepted")
    Do $$$AssertStatusOK(status(4),"Constraint: upper boundary 5000 W accepted")
}

Method TestOneManyDeletion()
{
    Set level=$TLEVEL, code=..NextCode()
    Try {
        TSTART
        Set hub=##class(IoT.Practice05).NewHub(code,"One-many test hub")
        Do ##class(IoT.Practice05).Check(hub.%Save())
        Set sensor=##class(IoT.Practice05).NewSensor(hub,code_"-S","C","Test Lab","1")
        Do ##class(IoT.Practice05).Check(sensor.%Save())
        Set hubId=hub.%Id(), sensorId=sensor.%Id()
        Set sensor="",hub=""
        Set scBlocked=##class(IoT.DeviceHub).%DeleteId(hubId)
        Set hubExists=##class(IoT.DeviceHub).%ExistsId(hubId)
        Set sensorExists=##class(IoT.Sensor).%ExistsId(sensorId)
        Set scDevice=##class(IoT.Sensor).%DeleteId(sensorId)
        Set scHub=##class(IoT.DeviceHub).%DeleteId(hubId)
        Set hubGone='##class(IoT.DeviceHub).%ExistsId(hubId)
    } Catch ex {
        Do ##class(IoT.Practice05).Rollback(level)
        Throw ex
    }
    Do ##class(IoT.Practice05).Rollback(level)
    Do $$$AssertStatusNotOK(scBlocked,"One-many: hub deletion blocked while device exists")
    Do $$$AssertTrue(hubExists,"One-many: hub remains")
    Do $$$AssertTrue(sensorExists,"One-many: sensor remains")
    Do $$$AssertStatusOK(scDevice,"One-many: sensor deleted separately")
    Do $$$AssertStatusOK(scHub,"One-many: empty hub can be deleted")
    Do $$$AssertTrue(hubGone,"One-many: hub removed after device deletion")
}

Method TestParentChildrenDeletion()
{
    Set level=$TLEVEL, code=..NextCode()
    Try {
        TSTART
        Set hub=##class(IoT.Practice05).NewHub(code,"Parent-children test hub")
        Do ##class(IoT.Practice05).Check(hub.%Save())
        Set sensor=##class(IoT.Practice05).NewSensor(hub,code_"-S","C","Test Lab","1")
        Set reading1=##class(IoT.Practice05).AddReading(sensor,"2026-12-17 10:00:00",23.5)
        Set reading2=##class(IoT.Practice05).AddReading(sensor,"2026-12-17 10:05:00",24.2)
        Do ##class(IoT.Practice05).Check(sensor.%Save())
        Set sensorId=sensor.%Id(), id1=reading1.%Id(), id2=reading2.%Id()
        Set existed1=##class(IoT.Reading).%ExistsId(id1)
        Set existed2=##class(IoT.Reading).%ExistsId(id2)
        Set reading1="",reading2="",sensor="",hub=""
        Set scDelete=##class(IoT.Sensor).%DeleteId(sensorId)
        Set parentGone='##class(IoT.Sensor).%ExistsId(sensorId)
        Set child1Gone='##class(IoT.Reading).%ExistsId(id1)
        Set child2Gone='##class(IoT.Reading).%ExistsId(id2)
    } Catch ex {
        Do ##class(IoT.Practice05).Rollback(level)
        Throw ex
    }
    Do ##class(IoT.Practice05).Rollback(level)
    Do $$$AssertTrue(existed1,"Parent-children: first reading existed before deletion")
    Do $$$AssertTrue(existed2,"Parent-children: second reading existed before deletion")
    Do $$$AssertStatusOK(scDelete,"Parent-children: sensor deleted")
    Do $$$AssertTrue(parentGone,"Parent-children: sensor no longer exists")
    Do $$$AssertTrue(child1Gone,"Parent-children: first reading automatically deleted")
    Do $$$AssertTrue(child2Gone,"Parent-children: second reading automatically deleted")
}

Method TestDeletion()
{
    Set level=$TLEVEL, code=..NextCode()
    Try {
        TSTART
        Set hub=##class(IoT.Practice05).NewHub(code,"Deletion test hub")
        Do ##class(IoT.Practice05).Check(hub.%Save())
        Set id=hub.%Id(), before=##class(IoT.DeviceHub).%ExistsId(id)
        Set hub=""
        Set scDelete=##class(IoT.DeviceHub).%DeleteId(id)
        Set after=##class(IoT.DeviceHub).%ExistsId(id)
    } Catch ex {
        Do ##class(IoT.Practice05).Rollback(level)
        Throw ex
    }
    Do ##class(IoT.Practice05).Rollback(level)
    Do $$$AssertTrue(before,"Deletion: object exists before deletion")
    Do $$$AssertStatusOK(scDelete,"Deletion: empty hub removed")
    Do $$$AssertTrue('after,"Deletion: object no longer exists")
}

Method NextCode() As %String
{
    Quit "UT-P05-"_$Increment(^Practice05TestSequence)
}
}
