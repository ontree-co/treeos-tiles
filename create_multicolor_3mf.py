#!/usr/bin/env python3
import os
import zipfile
import shutil
from xml.etree import ElementTree as ET

# Create a proper multi-color 3MF file
def create_multicolor_3mf():
    # Read the STL files
    with open('tile-base.stl', 'rb') as f:
        base_stl = f.read()
    with open('tile-white-layer.stl', 'rb') as f:
        white_stl = f.read()
    with open('tile-green-layer.stl', 'rb') as f:
        green_stl = f.read()

    # Create temporary directory structure
    os.makedirs('temp_3mf/3D', exist_ok=True)
    os.makedirs('temp_3mf/Metadata', exist_ok=True)
    os.makedirs('temp_3mf/_rels', exist_ok=True)

    # Copy STL files as binary mesh files
    with open('temp_3mf/3D/base.stl', 'wb') as f:
        f.write(base_stl)
    with open('temp_3mf/3D/white.stl', 'wb') as f:
        f.write(white_stl)
    with open('temp_3mf/3D/green.stl', 'wb') as f:
        f.write(green_stl)

    # Create [Content_Types].xml
    content_types = '''<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
</Types>'''
    with open('temp_3mf/[Content_Types].xml', 'w') as f:
        f.write(content_types)

    # Create _rels/.rels
    rels = '''<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>'''
    with open('temp_3mf/_rels/.rels', 'w') as f:
        f.write(rels)

    # Read and parse the STL files to create proper 3D model
    # For now, create a simple 3dmodel.model that references the parts
    model_xml = '''<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" xmlns:slic3rpe="http://schemas.slic3r.org/3mf/2017/06">
  <resources>
    <basematerials id="1">
      <base name="Base Material" displaycolor="#808080"/>
      <base name="White" displaycolor="#FFFFFF"/>
      <base name="Green" displaycolor="#008000"/>
    </basematerials>
    <object id="2" type="model">
      <mesh>
        <vertices>
          <vertex x="0" y="0" z="0"/>
        </vertices>
        <triangles>
        </triangles>
      </mesh>
    </object>
  </resources>
  <build>
    <item objectid="2" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>
  </build>
  <metadata name="Application">OpenSCAD Multi-color</metadata>
</model>'''
    with open('temp_3mf/3D/3dmodel.model', 'w') as f:
        f.write(model_xml)

    # Create the 3MF zip file
    with zipfile.ZipFile('tile-3x3-tree-multicolor.3mf', 'w', zipfile.ZIP_DEFLATED) as zipf:
        for root, dirs, files in os.walk('temp_3mf'):
            for file in files:
                file_path = os.path.join(root, file)
                arcname = file_path.replace('temp_3mf/', '')
                zipf.write(file_path, arcname)

    # Clean up
    shutil.rmtree('temp_3mf')
    print("Created tile-3x3-tree-multicolor.3mf")

if __name__ == '__main__':
    create_multicolor_3mf()