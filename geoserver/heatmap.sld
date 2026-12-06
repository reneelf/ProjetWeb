<?xml version="1.0" encoding="UTF-8"?>
<StyledLayerDescriptor version="1.0.0" xmlns="http://www.opengis.net/sld" xmlns:ogc="http://www.opengis.net/ogc"
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:schemaLocation="http://www.opengis.net/sld http://schemas.opengis.net/sld/1.0.0/StyledLayerDescriptor.xsd">
 <NamedLayer><Name>heatmap</Name><UserStyle><Title>Heatmap</Title>
  <FeatureTypeStyle>
   <Transformation>
    <ogc:Function name="vec:Heatmap">
     <ogc:Function name="parameter"><ogc:Literal>data</ogc:Literal></ogc:Function>
     <ogc:Function name="parameter"><ogc:Literal>radiusPixels</ogc:Literal><ogc:Literal>60</ogc:Literal></ogc:Function>
     <ogc:Function name="parameter"><ogc:Literal>pixelsPerCell</ogc:Literal><ogc:Literal>8</ogc:Literal></ogc:Function>
     <ogc:Function name="parameter"><ogc:Literal>outputBBOX</ogc:Literal><ogc:Function name="env"><ogc:Literal>wms_bbox</ogc:Literal></ogc:Function></ogc:Function>
     <ogc:Function name="parameter"><ogc:Literal>outputWidth</ogc:Literal><ogc:Function name="env"><ogc:Literal>wms_width</ogc:Literal></ogc:Function></ogc:Function>
     <ogc:Function name="parameter"><ogc:Literal>outputHeight</ogc:Literal><ogc:Function name="env"><ogc:Literal>wms_height</ogc:Literal></ogc:Function></ogc:Function>
    </ogc:Function>
   </Transformation>
   <Rule><RasterSymbolizer>
     <Geometry><ogc:PropertyName>geom</ogc:PropertyName></Geometry>
     <Opacity>0.7</Opacity>
     <ColorMap type="ramp">
      <ColorMapEntry color="#FFFFFF" quantity="0"    opacity="0"/>
      <ColorMapEntry color="#0000FF" quantity="0.1"  opacity="0.4"/>
      <ColorMapEntry color="#00FF00" quantity="0.3"/>
      <ColorMapEntry color="#FFFF00" quantity="0.5"/>
      <ColorMapEntry color="#FF0000" quantity="1"/>
     </ColorMap>
   </RasterSymbolizer></Rule>
  </FeatureTypeStyle>
 </UserStyle></NamedLayer>
</StyledLayerDescriptor>
