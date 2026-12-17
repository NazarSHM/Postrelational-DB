Class IoT.HubStore Extends %RegisteredObject
{

/// Direct SQL access used by the CSP page and the REST GET collection route.
ClassMethod ListHubs() As %DynamicArray
{
    Set stmt=##class(%SQL.Statement).%New()
    Set sc=stmt.%Prepare("SELECT ID, Code, Name FROM IoT.DeviceHub ORDER BY ID")
    If $SYSTEM.Status.IsError(sc) Throw ##class(%Exception.StatusException).CreateFromStatus(sc)
    Set rs=stmt.%Execute()
    Set rows=[]
    While rs.%Next() {
        Set row={"id":(rs.%Get("ID")),"code":(rs.%Get("Code")),"name":(rs.%Get("Name"))}
        Do rows.%Push(row)
    }
    If rs.%SQLCODE<0 Throw ##class(%Exception.General).%New(rs.%Message,999)
    Quit rows
}

ClassMethod Response(status As %Integer, message As %String, id As %String = "") As %DynamicObject
{
    Set result={"status":(status),"message":(message),"id":(id)}
    Do result.%Set("ok",(status<300),"boolean")
    Quit result
}

ClassMethod IsValid(code As %String, name As %String) As %Boolean
{
    Quit (code'="")&(name'="")&($Length(code)<=50)&($Length(name)<=50)
}

ClassMethod CreateHub(code As %String, name As %String) As %DynamicObject
{
    Set code=$ZStrip(code,"<>W"), name=$ZStrip(name,"<>W")
    If '..IsValid(code,name) Quit ..Response(400,"Code and name must contain 1-50 characters.")
    Set hub=##class(IoT.DeviceHub).%New()
    Set hub.Code=code, hub.Name=name
    Set sc=hub.%Save()
    If $SYSTEM.Status.IsError(sc) Quit ..Response(409,$SYSTEM.Status.GetErrorText(sc))
    Quit ..Response(201,"Hub created.",hub.%Id())
}

ClassMethod UpdateHub(id As %String, code As %String, name As %String) As %DynamicObject
{
    Set code=$ZStrip(code,"<>W"), name=$ZStrip(name,"<>W")
    If '..IsValid(code,name) Quit ..Response(400,"Code and name must contain 1-50 characters.")
    If id'?1.N Quit ..Response(400,"Invalid hub ID.")
    Set hub=##class(IoT.DeviceHub).%OpenId(id,0,.sc)
    If '$IsObject(hub) Quit ..Response(404,"Hub not found.")
    Set hub.Code=code, hub.Name=name
    Set sc=hub.%Save()
    If $SYSTEM.Status.IsError(sc) Quit ..Response(409,$SYSTEM.Status.GetErrorText(sc))
    Quit ..Response(200,"Hub updated.",id)
}

ClassMethod DeleteHub(id As %String) As %DynamicObject
{
    If id'?1.N Quit ..Response(400,"Invalid hub ID.")
    Set hub=##class(IoT.DeviceHub).%OpenId(id,0,.sc)
    If '$IsObject(hub) Quit ..Response(404,"Hub not found.")
    If hub.Devices.Count()>0 Quit ..Response(409,"Cannot delete a hub with connected devices.")
    Set hub=""
    Set sc=##class(IoT.DeviceHub).%DeleteId(id)
    If $SYSTEM.Status.IsError(sc) Quit ..Response(409,$SYSTEM.Status.GetErrorText(sc))
    Quit ..Response(200,"Hub deleted.",id)
}
}
