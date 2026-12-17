# Practice 02 — Globals and Lists

An ObjectScript console program for storing IoT sensor measurements in an InterSystems IRIS global.

## Data model

`^Practice02Readings(deviceId,dateKey,readingId,format)`

- `deviceId`, `readingId`: positive numeric identifiers.
- `dateKey`: validated calendar date in ISO form (YYYY-MM-DD).
- `format`: string identifying the representation, `text` or `system`.

The four subscripts represent three semantic categories: number, date, and string. IRIS stores the date key as a string, not a separately typed date subscript. Both nodes contain the same measurement in different representations: a pipe-delimited string and a system list created with `$LISTBUILD`.

The program reads all measurement parameters interactively, validates them, prevents replacing an existing reading, and demonstrates `$GET`, `$DATA`, `$ORDER`, `$QUERY` and string/system list functions.

## Run on InterSystems IRIS

Tested with InterSystems IRIS Community Edition 2026.1 in a Linux container under Docker Desktop (WSL 2). The container exposes its ports on localhost only. Use these commands for a new local instance:

```powershell
docker pull intersystems/iris-community:latest-em
docker run --rm --user 0:0 -v postrelational-iris-data:/durable --entrypoint /bin/sh intersystems/iris-community:latest-em -c "chown 51773:51773 /durable"
docker run -d --name postrelational-iris -p 127.0.0.1:52773:52773 -p 127.0.0.1:1972:1972 -v postrelational-iris-data:/durable -e ISC_DATA_DIRECTORY=/durable/iris intersystems/iris-community:latest-em
```

If the container already exists, use `docker start postrelational-iris` instead of creating it again. The named volume preserves the IRIS data.

From this directory, copy the class and enter the USER namespace:

```powershell
docker cp .\Practice02.Globals.cls postrelational-iris:/tmp/Practice02.Globals.cls
docker exec -it postrelational-iris iris session iris -U USER
```

In the IRIS terminal:

```objectscript
Set sc = $SYSTEM.OBJ.Load("/tmp/Practice02.Globals.cls","ck")
Do ##class(Practice02.Globals).Run()
```

Example input (one value per line):

```text
101
2026-12-17
1
Temperature
23.5
C
```

Observed results: the text node has data status 1; its parent has descendants but no value (status 10); both list representations return the reading 23.5 and have three items. The array traversal prints both stored nodes. Input with a leading space before the device ID was rejected. Choose a new reading ID for another record.

`Show()` iterates through all device IDs using `$ORDER` and all value-bearing nodes using `$QUERY`; the number of traversal iterations grows linearly with the number of devices and nodes, respectively. Each measurement intentionally occupies two value-bearing nodes for demonstration.
