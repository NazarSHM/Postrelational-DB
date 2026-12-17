Class IoT.HubREST Extends %CSP.REST
{
Parameter CONTENTTYPE = "application/json";

XData UrlMap
{
<Routes>
  <Route Url="/hubs" Method="GET" Call="GetHubs"/>
  <Route Url="/hubs" Method="POST" Call="PostHub"/>
  <Route Url="/hubs/:id" Method="PUT" Call="PutHub"/>
  <Route Url="/hubs/:id" Method="DELETE" Call="RemoveHub"/>
</Routes>
}

ClassMethod GetHubs() As %Status
{
    Try {
        Set rows=##class(IoT.HubStore).ListHubs()
        Write rows.%ToJSON()
    } Catch ex {
        Do ..Send(##class(IoT.HubStore).Response(500,"Unable to read hubs."))
    }
    Quit 1
}

ClassMethod PostHub() As %Status
{
    Try {
        Set body=##class(%DynamicAbstractObject).%FromJSON(%request.Content)
        Set result=##class(IoT.HubStore).CreateHub(body.%Get("code"),body.%Get("name"))
    } Catch ex {
        Set result=##class(IoT.HubStore).Response(400,"Invalid request or unable to create hub.")
    }
    Quit ..Send(result)
}

ClassMethod PutHub(id As %String) As %Status
{
    Try {
        Set body=##class(%DynamicAbstractObject).%FromJSON(%request.Content)
        Set result=##class(IoT.HubStore).UpdateHub(id,body.%Get("code"),body.%Get("name"))
    } Catch ex {
        Set result=##class(IoT.HubStore).Response(400,"Invalid request or unable to update hub.")
    }
    Quit ..Send(result)
}

ClassMethod RemoveHub(id As %String) As %Status
{
    Try {
        Set result=##class(IoT.HubStore).DeleteHub(id)
    } Catch ex {
        Set result=##class(IoT.HubStore).Response(500,"Unable to delete hub.")
    }
    Quit ..Send(result)
}

ClassMethod Send(result As %DynamicObject) As %Status
{
    Set %response.Status=$Select(result.status=201:"201 Created",result.status=400:"400 Bad Request",result.status=404:"404 Not Found",result.status=409:"409 Conflict",result.status=500:"500 Internal Server Error",1:"200 OK")
    Write result.%ToJSON()
    Quit 1
}
}
