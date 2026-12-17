Class IoT.HubSOAP Extends %SOAP.WebService
{
Parameter SERVICENAME = "IoTHubService";
Parameter NAMESPACE = "urn:IoT:HubService";
Parameter USECLASSNAMESPACES = 0;

Method CreateHub(code As %String, name As %String) As IoT.HubResult [ WebMethod ]
{
    Quit ##class(IoT.HubResult).FromResponse(##class(IoT.HubStore).CreateHub(code,name))
}

Method UpdateHub(id As %String, code As %String, name As %String) As IoT.HubResult [ WebMethod ]
{
    Quit ##class(IoT.HubResult).FromResponse(##class(IoT.HubStore).UpdateHub(id,code,name))
}

Method DeleteHub(id As %String) As IoT.HubResult [ WebMethod ]
{
    Quit ##class(IoT.HubResult).FromResponse(##class(IoT.HubStore).DeleteHub(id))
}
}
