Class IoT.Practice07 Extends %RegisteredObject
{

/// Create or reopen the three document collections, save and read all documents.
ClassMethod Run() As %Status
{
    Set sc=1
    Try {
        Write !,"Practice 7 - IoT document model",!
        Set hubs=..OpenCollection("IoTDocs.Hub","Code")
        Set sensors=..OpenCollection("IoTDocs.Sensor","SerialNumber")
        Set actuators=..OpenCollection("IoTDocs.Actuator","SerialNumber")

        Set hubDocs=..HubDocuments()
        Set sensorDocs=..SensorDocuments()
        Set actuatorDocs=..ActuatorDocuments()

        // Save the referenced collections before saving the documents that use them.
        Do ..SaveDocuments(hubs,hubDocs,"Code")
        Do ..SaveDocuments(sensors,sensorDocs,"SerialNumber")
        Do ..SaveDocuments(actuators,actuatorDocs,"SerialNumber")

        // Read JSON back from DocDB, not from the source arrays.
        Do ..PrintCollection("IoTDocs.Hub",hubs,hubDocs,"Code")
        Do ..PrintCollection("IoTDocs.Sensor",sensors,sensorDocs,"SerialNumber")
        Do ..PrintCollection("IoTDocs.Actuator",actuators,actuatorDocs,"SerialNumber")

        Do ..VerifyLinks(hubs,sensors,actuators,sensorDocs,actuatorDocs)
        Write !,"Total documents: ",hubs.%Size()+sensors.%Size()+actuators.%Size(),!
        Write "All document checks passed.",!
    } Catch ex {
        Set sc=ex.AsStatus()
        Do $SYSTEM.Status.DisplayError(sc)
    }
    Quit sc
}

/// Each collection has one unique projected natural key for references and updates.
ClassMethod OpenCollection(name As %String, key As %String) As %DocDB.Database
{
    If $SYSTEM.DocDB.Exists(name) {
        Set db=##class(%DocDB.Database).%GetDatabase(name)
    } Else {
        Set db=##class(%DocDB.Database).%CreateDatabase(name)
        Do db.%CreateProperty(key,"%String","$."_key,1)
    }
    Quit db
}

/// Look up the system document ID before inserting or replacing the document.
ClassMethod SaveDocuments(db As %DocDB.Database, documents As %DynamicArray, key As %String)
{
    For i=0:1:documents.%Size()-1 {
        Set doc=documents.%Get(i), value=doc.%Get(key)
        Set filter=[]
        Do filter.%Push(key), filter.%Push(value), filter.%Push("=")
        Set result=db.%FindDocuments(filter,["%DocumentId"])
        Do ..Require(result.sqlcode>=0,"Document lookup failed for "_value)
        Set rows=result.%Get("content")
        If '$IsObject(rows) {
            Do ..Require(result.sqlcode=100,"Unexpected lookup response for "_value)
            Set rows=[]
        }
        Do ..Require(rows.%Size()<=1,"Duplicate document key: "_value)
        If rows.%Size()=0 {
            Set saved=db.%SaveDocument(doc)
        } Else {
            Set row=rows.%Get(0)
            Set id=row.%Get("%DocumentId")
            Do ..Require(id'="","Missing document ID for "_value)
            Set saved=db.%SaveDocument(doc,id)
        }
    }
}

/// Read every seeded document by unique key and ensure no extra documents exist.
ClassMethod PrintCollection(name As %String, db As %DocDB.Database, documents As %DynamicArray, key As %String)
{
    Set count=db.%Size()
    Do ..Require(count=documents.%Size(),"Unexpected document count in "_name)
    Write !,"--- ",name," ---",!
    For i=0:1:documents.%Size()-1 {
        Set code=documents.%Get(i).%Get(key)
        Set doc=db.%GetDocumentByKey(key,code)
        Do ..Require($IsObject(doc),"Missing document: "_code)
        Write doc.%ToJSON(),!
    }
    Write "Documents: ",count,!
}

/// Verify normalized references and embedded children using persisted documents.
ClassMethod VerifyLinks(hubs As %DocDB.Database, sensors As %DocDB.Database, actuators As %DocDB.Database, sensorDocs As %DynamicArray, actuatorDocs As %DynamicArray)
{
    Write !,"--- Relationship checks ---",!
    Set hubLinks=0, sensorLinks=0, embeddedLocations=0, embeddedReadings=0
    For i=0:1:sensorDocs.%Size()-1 {
        Set sensor=sensors.%GetDocumentByKey("SerialNumber",sensorDocs.%Get(i).SerialNumber)
        Set hub=hubs.%GetDocumentByKey("Code",sensor.HubCode)
        Do ..Require($IsObject(hub),"Missing hub for "_sensor.SerialNumber)
        Set hubLinks=hubLinks+1
        Do ..Require($IsObject(sensor.Location),"Missing embedded sensor location")
        Set embeddedLocations=embeddedLocations+1
        Do ..Require(sensor.Readings.%Size()=2,"Expected two embedded readings")
        Set embeddedReadings=embeddedReadings+sensor.Readings.%Size()
    }
    For i=0:1:actuatorDocs.%Size()-1 {
        Set actuator=actuators.%GetDocumentByKey("SerialNumber",actuatorDocs.%Get(i).SerialNumber)
        Set hub=hubs.%GetDocumentByKey("Code",actuator.HubCode)
        Do ..Require($IsObject(hub),"Missing hub for "_actuator.SerialNumber)
        Set hubLinks=hubLinks+1
        Set sensor=sensors.%GetDocumentByKey("SerialNumber",actuator.ControlSensorSerialNumber)
        Do ..Require($IsObject(sensor),"Missing control sensor for "_actuator.SerialNumber)
        Do ..Require(sensor.HubCode=actuator.HubCode,"Control sensor belongs to another hub")
        Set sensorLinks=sensorLinks+1
        Do ..Require($IsObject(actuator.Location),"Missing embedded actuator location")
        Set embeddedLocations=embeddedLocations+1
    }
    Write "Device -> hub references: ",hubLinks,!
    Write "Actuator -> sensor references: ",sensorLinks,!
    Write "Embedded locations: ",embeddedLocations,!
    Write "Embedded readings: ",embeddedReadings,!
}

ClassMethod Require(condition As %Boolean, message As %String)
{
    If 'condition {
        Throw ##class(%Exception.General).%New(message,999)
    }
}

ClassMethod HubDocuments() As %DynamicArray
{
    Set docs=[
        {"Code":"DOC-H01","Name":"Home hub"},
        {"Code":"DOC-H02","Name":"Greenhouse hub"},
        {"Code":"DOC-H03","Name":"Office hub"},
        {"Code":"DOC-H04","Name":"Server room hub"}
    ]
    Quit docs
}

ClassMethod SensorDocuments() As %DynamicArray
{
    Set docs=[
        {
            "SerialNumber":"DOC-S01",
            "Name":"Room temperature sensor",
            "IsOnline":true,
            "HubCode":"DOC-H01",
            "Location":{"Building":"Home Lab","Room":"101"},
            "Tags":["temperature","indoor"],
            "Unit":"C",
            "CalibrationOffset":0.2,
            "Thresholds":{"warning":28,"critical":32},
            "Readings":[
                {"MeasuredAt":"2026-12-17 10:00:00","Value":23.5},
                {"MeasuredAt":"2026-12-17 10:05:00","Value":24.2}
            ]
        },
        {
            "SerialNumber":"DOC-S02",
            "Name":"Air humidity sensor",
            "IsOnline":true,
            "HubCode":"DOC-H02",
            "Location":{"Building":"Greenhouse","Room":"201"},
            "Tags":["humidity","indoor"],
            "Unit":"%RH",
            "CalibrationOffset":-0.5,
            "Thresholds":{"warning":45,"critical":30},
            "Readings":[
                {"MeasuredAt":"2026-12-17 10:00:00","Value":58.2},
                {"MeasuredAt":"2026-12-17 10:05:00","Value":54.7}
            ]
        },
        {
            "SerialNumber":"DOC-S03",
            "Name":"CO2 sensor",
            "IsOnline":true,
            "HubCode":"DOC-H03",
            "Location":{"Building":"Office","Room":"302"},
            "Tags":["co2","air-quality"],
            "Unit":"ppm",
            "CalibrationOffset":0,
            "Thresholds":{"warning":1000,"critical":1500},
            "Readings":[
                {"MeasuredAt":"2026-12-17 10:00:00","Value":760},
                {"MeasuredAt":"2026-12-17 10:05:00","Value":920}
            ]
        },
        {
            "SerialNumber":"DOC-S04",
            "Name":"Server room temperature sensor",
            "IsOnline":true,
            "HubCode":"DOC-H04",
            "Location":{"Building":"Server Room","Room":"401"},
            "Tags":["temperature","infrastructure"],
            "Unit":"C",
            "CalibrationOffset":0.1,
            "Thresholds":{"warning":27,"critical":32},
            "Readings":[
                {"MeasuredAt":"2026-12-17 10:00:00","Value":26.4},
                {"MeasuredAt":"2026-12-17 10:05:00","Value":27.4}
            ]
        }
    ]
    Quit docs
}

ClassMethod ActuatorDocuments() As %DynamicArray
{
    Set docs=[
        {
            "SerialNumber":"DOC-A01",
            "Name":"Ventilation fan",
            "IsOnline":true,
            "HubCode":"DOC-H01",
            "Location":{"Building":"Home Lab","Room":"101"},
            "Tags":["ventilation","power"],
            "PowerWatts":60,
            "IsActive":false,
            "ControlSensorSerialNumber":"DOC-S01"
        },
        {
            "SerialNumber":"DOC-A02",
            "Name":"Humidifier",
            "IsOnline":true,
            "HubCode":"DOC-H02",
            "Location":{"Building":"Greenhouse","Room":"201"},
            "Tags":["humidity","power"],
            "PowerWatts":120,
            "IsActive":false,
            "ControlSensorSerialNumber":"DOC-S02"
        },
        {
            "SerialNumber":"DOC-A03",
            "Name":"Fresh air fan",
            "IsOnline":true,
            "HubCode":"DOC-H03",
            "Location":{"Building":"Office","Room":"302"},
            "Tags":["ventilation","air-quality"],
            "PowerWatts":180,
            "IsActive":false,
            "ControlSensorSerialNumber":"DOC-S03"
        },
        {
            "SerialNumber":"DOC-A04",
            "Name":"Cooling unit",
            "IsOnline":true,
            "HubCode":"DOC-H04",
            "Location":{"Building":"Server Room","Room":"401"},
            "Tags":["cooling","power"],
            "PowerWatts":1200,
            "IsActive":true,
            "ControlSensorSerialNumber":"DOC-S04"
        }
    ]
    Quit docs
}
}
