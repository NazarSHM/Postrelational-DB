"""Generate the IRIS CSP class from its HTML template. No third-party dependencies."""
from pathlib import Path
root = Path(__file__).resolve().parents[1]
html = (root / "web/page.html").read_text(encoding="utf-8")
out = ['Class IoT.HubPage Extends %CSP.Page','{','Parameter CONTENTTYPE = "text/html";','Parameter CHARSET = "UTF-8";','',
       'ClassMethod OnPage() As %Status','{','    Set rows=##class(IoT.HubStore).ListHubs()']
for line in html.splitlines():
    if "<!--COUNT-->" in line:
        before, after = line.split("<!--COUNT-->")
        out.append('    Write "'+before.replace('"','""')+'",rows.%Size(),"'+after.replace('"','""')+'",!')
    elif line.strip()=="<!--ROWS-->":
        out.extend(['    If rows.%Size()=0 {',
                    '        Write "<tr><td class=""empty"" colspan=""4"">No hubs found.</td></tr>",!',
                    '    }',
                    '    For i=0:1:rows.%Size()-1 {',
                    '        Set row=rows.%Get(i)',
                    '        Set id=..Escape(row.id), code=..Escape(row.code), name=..Escape(row.name)',
                    '        Write "<tr data-id=""",id,"""><td>",id,"</td><td>",code,"</td><td>",name,"</td>"',
                    '        Write "<td><div class=""row-actions""><button type=""button"" class=""small"" data-action=""edit"">Edit</button>"',
                    '        Write "<button type=""button"" class=""small danger"" data-action=""delete"">Delete</button></div></td></tr>",!',
                    '    }'])
    else:
        # Keep ObjectScript source lines short, even for CSS. Do not insert newlines inside source strings.
        chunks=[line[i:i+400] for i in range(0,len(line),400)] or [""]
        for j,chunk in enumerate(chunks):
            out.append('    Write "'+chunk.replace('"','""')+'"'+(',!' if j==len(chunks)-1 else ''))
out.extend(['    Quit 1','}','',
            'ClassMethod Escape(value As %String) As %String','{',
            '    Quit $ZConvert(value,"O","HTML")','}','}'])
(root / "src/IoT.HubPage.cls").write_text("\n".join(out)+"\n",encoding="utf-8")
