# Équivalent PowerShell de setup.sh : à lancer depuis la racine du projet
#   powershell -ExecutionPolicy Bypass -File geoserver\setup.ps1
$G = "http://localhost:8080/geoserver/rest"
$h = @{ Authorization = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("admin:geoserver")) }

function Send($method, $url, $body, $type = "application/json") {
    try { Invoke-RestMethod -Method $method -Uri $url -Headers $h -ContentType $type -Body $body | Out-Null; Write-Host "OK  $method $url" }
    catch {
        $detail = ""
        try { $r = New-Object IO.StreamReader($_.Exception.Response.GetResponseStream()); $detail = $r.ReadToEnd() } catch {}
        Write-Host "ERR $method $url : $($_.Exception.Message) $detail"
    }
}

Send Post "$G/workspaces" '{"workspace":{"name":"escape"}}'
Send Post "$G/workspaces/escape/datastores" '{"dataStore":{"name":"escape_db","connectionParameters":{"entry":[{"@key":"host","$":"db"},{"@key":"port","$":"5432"},{"@key":"database","$":"mydb"},{"@key":"user","$":"postgres"},{"@key":"passwd","$":"postgres"},{"@key":"schema","$":"public"},{"@key":"dbtype","$":"postgis"}]}}}'
Send Post "$G/workspaces/escape/datastores/escape_db/featuretypes" '{"featureType":{"name":"objet"}}'
Send Post "$G/styles" '{"style":{"name":"heatmap","filename":"heatmap.sld"}}'
$sld = [IO.File]::ReadAllBytes((Join-Path $PSScriptRoot "heatmap.sld"))
Send Put "$G/styles/heatmap" $sld "application/vnd.ogc.sld+xml"
Send Put "$G/layers/escape:objet" '{"layer":{"defaultStyle":{"name":"heatmap"}}}'
Write-Host "Termine. Test : http://localhost:8080/geoserver/escape/wms?service=WMS&version=1.1.0&request=GetMap&layers=escape:objet&bbox=-180,-90,180,90&width=768&height=384&srs=EPSG:4326&format=image/png"
