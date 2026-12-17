Class IoT.HubResult Extends (%RegisteredObject, %XML.Adaptor)
{
Property Success As %Boolean;
Property StatusCode As %Integer;
Property Message As %String(MAXLEN = 1000);
Property HubId As %String;

ClassMethod FromResponse(payload As %DynamicObject) As IoT.HubResult
{
    Set result=..%New()
    Set result.Success=payload.ok, result.StatusCode=payload.status
    Set result.Message=$Extract(payload.message,1,1000), result.HubId=payload.id
    Quit result
}
}
