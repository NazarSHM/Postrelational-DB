Class IoT.DeviceHub Extends %Persistent
{
Property Code As %String [ Required ];

Property Name As %String [ Required ];

Relationship Devices As IoT.Device [ Cardinality = many, Inverse = Hub ];

Index CodeIdx On Code [ Unique ];

/// COS-based query: traverse the hub data global and open objects by ID.
Query HubInventory() As %Query(ROWSPEC = "HubId:%String,HubCode:%String,HubName:%String,DeviceCount:%Integer") [ SqlProc ]
{
}

ClassMethod HubInventoryExecute(ByRef qHandle As %Binary) As %Status
{
    // ID=0 is the counter node in the default persistent storage.
    Set qHandle=0
    Quit 1
}

ClassMethod HubInventoryFetch(ByRef qHandle As %Binary, ByRef Row As %List, ByRef AtEnd As %Integer = 0) As %Status
{
    Set Row="", AtEnd=0
    Set qHandle=$Order(^IoT.DeviceHubD(qHandle))
    If qHandle="" {
        Set AtEnd=1
        Quit 1
    }
    Set hub=##class(IoT.DeviceHub).%OpenId(qHandle,0,.sc)
    If $SYSTEM.Status.IsError(sc) Quit sc
    Set Row=$ListBuild(hub.%Id(),hub.Code,hub.Name,hub.Devices.Count())
    Quit 1
}

ClassMethod HubInventoryClose(ByRef qHandle As %Binary) As %Status
{
    Set qHandle=""
    Quit 1
}
}
