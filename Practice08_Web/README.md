# Practice 08 — Web (CSP, REST, SOAP)

Manage the `IoT.DeviceHub` objects created in Practice 04. The existing IoT persistent classes and records stay in the USER namespace.

## Architecture

- **IoT.HubPage** extends `%CSP.Page`: renders the entire hub table from a direct SQL query against `IoT.DeviceHub`. The table refreshes from CSP after mutations.
- **IoT.HubStore**: shared object CRUD and validation, using `%New`, `%OpenId`, `%Save`, `%DeleteId`. The existing unique Code constraint is enforced by IRIS. Hubs with associated devices cannot be deleted.
- **IoT.HubREST** extends `%CSP.REST`: maps JSON HTTP requests to HubStore.
- **IoT.HubSOAP** extends `%SOAP.WebService`: exposes CreateHub, UpdateHub and DeleteHub as SOAP operations with typed XML results (IoT.HubResult).
- **Browser clients**: two distinct request functions in the CSP page, with a service selector. REST sends JSON and HTTP verbs; SOAP sends XML envelopes. Neither client modifies the database directly.
- **IoT.WebSetup** creates two local web applications with password authentication; existing applications are not modified.

## Endpoints

| Protocol | Operation | URL / method |
|---|---|---|
| CSP | Display hubs | `/csp/iot08/IoT.HubPage.cls` |
| REST | List | GET `/csp/iot08api/hubs` |
| REST | Create | POST `/csp/iot08api/hubs` |
| REST | Update | PUT `/csp/iot08api/hubs/:id` |
| REST | Delete | DELETE `/csp/iot08api/hubs/:id` |
| SOAP | Create, update, delete | POST `/csp/iot08/IoT.HubSOAP.cls` |
| SOAP | WSDL | `/csp/iot08/IoT.HubSOAP.cls?WSDL=1` |

REST writes JSON `{"code":"P08-REST","name":"REST demo hub"}`. SOAP uses `urn:IoT:HubService` and the default SOAP 1.1 action pattern `urn:IoT:HubService/IoT.HubSOAP.CreateHub` (respectively UpdateHub, DeleteHub). For example:

```xml
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    <CreateHub xmlns="urn:IoT:HubService">
      <code>P08-SOAP</code>
      <name>SOAP demo hub</name>
    </CreateHub>
  </soap:Body>
</soap:Envelope>
```

## Setup in the existing IRIS container

In PowerShell, from the Practice08_Web folder:

```powershell
docker start postrelational-iris
docker exec postrelational-iris mkdir -p /tmp/practice08
docker cp .\src\. postrelational-iris:/tmp/practice08/
docker exec -it postrelational-iris iris session iris -U USER
```

IRIS terminal (administrator):

```objectscript
Set sc=$SYSTEM.OBJ.LoadDir("/tmp/practice08","ck")
Set sc=##class(IoT.WebSetup).Install()
```

Open **http://127.0.0.1:52773/csp/iot08/IoT.HubPage.cls** and log in using your local IRIS account. If the API requests require separate authentication, select **API sign-in** and enter the same IRIS credentials. The credential header is kept only in the open browser tab's memory. Do not expose the container ports publicly or include credentials in Git, reports, or screenshots. The HTTP setup is intended for loopback only.

## Repair of an existing REST application

For an installation made before the REST configuration fix, the installer does not overwrite existing applications. From the IRIS terminal, change only the lab's REST application:

```objectscript
ZN "%SYS"
Kill fix
Set fix("CSPZENEnabled")=1
Set fix("ServeFiles")=0
Set sc=##class(Security.Applications).Modify("/csp/iot08api",.fix)
Do $SYSTEM.Status.DisplayError(sc)
ZN "USER"
```

These settings were verified on IRIS Community 2026.1: authenticated GET /hubs returned HTTP 200 and seven hub records. Password authentication remains enabled.

## Demonstration

1. Confirm that previous hubs are listed.
2. Select **REST**. Create a hub with code P08-REST and any valid name, edit its name, then delete only that new test hub.
3. Select **SOAP**. Repeat with code P08-SOAP.
4. Verify the table again contains the original hubs and that both protocols show success messages.
5. Optional: open the WSDL endpoint and test GET /hubs using Postman and local IRIS Basic authentication.

The HTML template and optional generator are in `web/`. The compiled class source is in `src/`; no HTML file needs to be copied into an IRIS filesystem. Rebuild with `python web/generate_csp.py` after template edits.

The browser smoke test in `tests/test_browser.py` uses simulated REST, SOAP and CSP HTTP responses; it is not an IRIS integration test. Install Playwright and its Chromium browser before running it, or use `CHROMIUM_PATH` to specify an existing browser. The separate Node.js unit test (`node tests/test_clients.js`) checks request verbs, URLs, SOAPAction and XML escaping with mocked responses. The full browser test requires its own compatible Chromium installation. Compile classes, configure web applications and verify service calls in the actual IRIS container before submitting results.

Listing N hubs is O(N) at application level, plus the SQL execution and sort costs. CRUD targets one hub by ID; internal costs depend on the IRIS indexes, validation, and relationship checks.
