"""Browser client smoke test against simulated HTTP responses, not a live IRIS server."""
import html
import os
import json
from pathlib import Path
from xml.etree import ElementTree as ET
from playwright.sync_api import sync_playwright

template = (Path(__file__).resolve().parents[1] / "web/page.html").read_text()
data = [{"id": str(i), "code": code, "name": name} for i, (code, name) in enumerate([
    ("P04-1-HOME", "Home hub"), ("P04-1-GREEN", "Greenhouse hub"),
    ("P04-2-HOME", "Home hub"), ("P04-2-GREEN", "Greenhouse hub"),
    ("P05-1-1", "IoT hub 1"), ("P05-1-2", "IoT hub 2"),
    ("P05-1-3", "IoT hub 3")], 1)]
counter = len(data)
calls = []
def render():
    rows = "".join(f'<tr data-id="{r["id"]}"><td>{r["id"]}</td><td>{html.escape(r["code"])}</td><td>{html.escape(r["name"])}</td><td><div class="row-actions"><button type="button" class="small" data-action="edit">Edit</button><button type="button" class="small danger" data-action="delete">Delete</button></div></td></tr>' for r in data)
    return template.replace("<!--ROWS-->", rows).replace("<!--COUNT-->", str(len(data)))

def mutate(action, args):
    global counter
    if action == "create":
        counter += 1
        data.append({"id": str(counter), "code": args["code"], "name": args["name"]})
    elif action == "update":
        next(r for r in data if r["id"] == args["id"]).update(code=args["code"], name=args["name"])
    elif action == "delete":
        data[:] = [r for r in data if r["id"] != args["id"]]
    return {"ok": True, "message": f"Hub {dict(create='created', update='updated', delete='deleted')[action]}.", "status": 201 if action == "create" else 200}

def route_handler(route):
    req = route.request
    if req.url.endswith("IoT.HubPage.cls"):
        route.fulfill(status=200, content_type="text/html", body=render())
    elif "/csp/iot08api/hubs" in req.url:
        action = {"POST": "create", "PUT": "update", "DELETE": "delete"}[req.method]
        args = json.loads(req.post_data or "{}")
        if action != "create":
            args["id"] = req.url.rsplit("/", 1)[-1]
        calls.append(("REST", action))
        result = mutate(action,args)
        route.fulfill(status=result["status"], content_type="application/json", body=json.dumps(result))
    elif req.url.endswith("IoT.HubSOAP.cls"):
        envelope = ET.fromstring(req.post_data)
        method = list(envelope.find("{http://schemas.xmlsoap.org/soap/envelope/}Body"))[0]
        action = dict(CreateHub="create", UpdateHub="update", DeleteHub="delete")[method.tag.rsplit("}",1)[-1]]
        assert req.headers["soapaction"] == '"urn:IoT:HubService/IoT.HubSOAP.'+method.tag.rsplit("}",1)[-1]+'"'
        args = {e.tag.rsplit("}",1)[-1]:e.text for e in method}
        calls.append(("SOAP",action))
        result = mutate(action,args)
        xml = f'<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"><soap:Body><Response xmlns="urn:IoT:HubService"><Result><Success>true</Success><StatusCode>{result["status"]}</StatusCode><Message>{result["message"]}</Message></Result></Response></soap:Body></soap:Envelope>'
        route.fulfill(status=200,content_type="text/xml",body=xml)
    else:
        route.fulfill(status=404,body="not found")

with sync_playwright() as pw:
    browser=pw.chromium.launch(headless=True, **({"executable_path": os.environ["CHROMIUM_PATH"]} if os.environ.get("CHROMIUM_PATH") else {}))
    page=browser.new_page(viewport={"width":1280,"height":800})
    page.route("http://127.0.0.1:52773/**",route_handler)
    page.on("dialog",lambda d:d.accept())
    page.goto("http://127.0.0.1:52773/csp/iot08/IoT.HubPage.cls")
    assert page.locator("#hubCount").inner_text()=="7"
    for mode in ["REST","SOAP"]:
        page.select_option("#transport",mode)
        page.fill("#code","P08-"+mode)
        page.fill("#name",mode+" test & hub")
        page.click("#submitButton")
        page.wait_for_function("document.getElementById('hubCount').textContent==='8'")
        row=page.locator("#hubRows tr",has_text="P08-"+mode)
        assert row.count()==1
        row.locator("button[data-action='edit']").click()
        page.fill("#name",mode+" edited <hub>")
        page.click("#submitButton")
        page.wait_for_function(f"document.getElementById('hubRows').textContent.includes('{mode} edited <hub>')")
        row.locator("button[data-action='delete']").click()
        page.wait_for_function("document.getElementById('hubCount').textContent==='7'")
        assert page.locator("#hubRows tr",has_text="P08-"+mode).count()==0
        assert page.locator("#status").inner_text()==mode+": Hub deleted."
    assert calls==[(m,a) for m in ["REST","SOAP"] for a in ["create","update","delete"]]
    browser.close()
    print("Mock HTTP browser checks passed: REST and SOAP create, update, delete; CSP table refresh.")
