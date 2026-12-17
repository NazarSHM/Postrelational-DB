Class IoT.WebSetup Extends %RegisteredObject
{

/// Run as an IRIS administrator from the USER namespace; no existing apps are changed.
ClassMethod Install() As %Status
{
    Set sc=1
    New $Namespace
    Set $Namespace="%SYS"
    Try {
        If '##class(Security.Applications).Exists("/csp/iot08",.app,.status) {
            Kill props
            Set props("NameSpace")="USER"
            Set props("Enabled")=1
            Set props("AutheEnabled")=32
            Set props("CSPZENEnabled")=1
            Set props("InbndWebServicesEnabled")=1
            Set props("Description")="Practice 8 IoT CSP and SOAP"
            Set sc=##class(Security.Applications).Create("/csp/iot08",.props)
            If $SYSTEM.Status.IsError(sc) Throw ##class(%Exception.StatusException).CreateFromStatus(sc)
        }
        Write !,"CSP/SOAP application: /csp/iot08",!
        If '##class(Security.Applications).Exists("/csp/iot08api",.app,.status) {
            Kill props
            Set props("NameSpace")="USER"
            Set props("Enabled")=1
            Set props("AutheEnabled")=32
            Set props("CSPZENEnabled")=1
            Set props("ServeFiles")=0
            Set props("DispatchClass")="IoT.HubREST"
            Set props("Description")="Practice 8 IoT REST API"
            Set sc=##class(Security.Applications).Create("/csp/iot08api",.props)
            If $SYSTEM.Status.IsError(sc) Throw ##class(%Exception.StatusException).CreateFromStatus(sc)
        }
        Write "REST application: /csp/iot08api",!
        Write "Both applications require password authentication.",!
    } Catch ex {
        Set sc=ex.AsStatus()
        Do $SYSTEM.Status.DisplayError(sc)
    }
    Quit sc
}
}
