#!/bin/sh
# Crée workspace "escape", store PostGIS, couche "objet" et style heatmap dans GeoServer.
G=http://localhost:8080/geoserver/rest; A=admin:geoserver; J='Content-Type: application/json'
curl -su $A -XPOST -H "$J" -d '{"workspace":{"name":"escape"}}' $G/workspaces
curl -su $A -XPOST -H "$J" $G/workspaces/escape/datastores -d '{"dataStore":{"name":"escape_db","connectionParameters":{"entry":[
 {"@key":"host","$":"db"},{"@key":"port","$":"5432"},{"@key":"database","$":"mydb"},{"@key":"user","$":"postgres"},
 {"@key":"passwd","$":"postgres"},{"@key":"schema","$":"public"},{"@key":"dbtype","$":"postgis"}]}}}'
curl -su $A -XPOST -H "$J" $G/workspaces/escape/datastores/escape_db/featuretypes -d '{"featureType":{"name":"objet"}}'
curl -su $A -XPOST -H "$J" $G/styles -d '{"style":{"name":"heatmap","filename":"heatmap.sld"}}'
curl -su $A -XPUT -H 'Content-Type: application/vnd.ogc.sld+xml' --data-binary @"$(dirname "$0")/heatmap.sld" $G/styles/heatmap
curl -su $A -XPUT -H "$J" $G/layers/escape:objet -d '{"layer":{"defaultStyle":{"name":"heatmap"}}}'
echo "OK -> http://localhost:8080/geoserver/escape/wms?service=WMS&version=1.1.0&request=GetMap&layers=escape:objet&bbox=-180,-90,180,90&width=768&height=384&srs=EPSG:4326&format=image/png"
